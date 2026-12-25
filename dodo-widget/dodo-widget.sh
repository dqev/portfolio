#!/bin/bash
# Dodo Payments desktop widget for macOS 26+ (unofficial community project).
#   Install:   bash dodo-widget.sh
#   Uninstall: bash dodo-widget.sh --uninstall
dir="$HOME/Dodo"; plist="$HOME/Library/LaunchAgents/com.dodo.widget.plist"
if [ "$1" = "--uninstall" ]; then
  launchctl bootout "gui/$(id -u)/com.dodo.widget" 2>/dev/null
  rm -f "$plist" "$dir/DodoWidget" "$dir/DodoWidget.swift"
  security delete-generic-password -s dodo-api-key >/dev/null 2>&1
  echo "Removed."; exit 0
fi
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 26 ] || { echo "Needs macOS 26 (Tahoe) or later."; exit 1; }
xcode-select -p >/dev/null 2>&1 || { xcode-select --install; echo "Finish installing the tools, then run this again."; exit 1; }

echo "Create an API key in the Dodo dashboard (read-only if offered)."
read -r -s -p "Paste API key (or press Return to keep the saved one): " key; echo
[ -n "$key" ] && security add-generic-password -U -a "$USER" -s dodo-api-key -w "$key"
security find-generic-password -s dodo-api-key >/dev/null 2>&1 || { echo "No API key saved."; exit 1; }
read -r -p "Payout cycle: 1) twice a month (default)  2) weekly  3) monthly : " choice
case "$choice" in 2) days="4, 11, 18, 25";; 3) days="11";; *) days="4, 18";; esac

mkdir -p "$dir" "$HOME/Library/LaunchAgents"
cat > "$dir/DodoWidget.swift" <<'SWIFT'
import SwiftUI

let payoutDays = [__DAYS__]
let logoSVG = #"""
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" fill="none" viewBox="0 0 121 121"><path fill="#c6fe1e" d="M60.5.5C27.364.5.5 27.364.5 60.5s26.864 60 60 60 60-26.864 60-60-26.864-60-60-60"/><mask id="a" width="91" height="76" x="18" y="27" maskUnits="userSpaceOnUse" style="mask-type:luminance"><path fill="#fff" d="M108.5 27.5h-90v75h90z"/></mask><g fill="#0d0d0d" mask="url(#a)"><path d="M53.341 44.804h-.04c-2.48-.712-5.104.712-5.944 3.064-.928 2.528.544 5.424 3.144 6.224 6.368 1.808 9.104-7.32 2.84-9.288"/><path d="M107.614 57.708c-8.2-17.96-34.36-10.528-36.776-15.232-7.08-11.112-20.296-17.352-34.584-14.136-2.2-.88-9.776-1.12-14.672 1.96l2.952 1.304c.224.096.16.072.488.192 1.336.504 1.104.36.144.888-2.2 1.288-4.944 2.784-6.656 5.032.072.104 3.768.992 3.768.992.064.016.752.088.6.392-12.088 19.088 8.296 47.896 18.192 63.4h28.648c-4.424-7.92-9.48-18.728-7.752-26.064.312-1.328.712-3.016 2.344-3.24 3.944-.632 9.224-.576 12.984-1h.056c.8-.04 20.384-2.528 25.072 9.68.4 1.12 1.32.392 1.688-.344 3.496-6.952 5.752-17.896 3.52-23.816zm-31.616-5.896c-1.376 2.456-2.312 5.648-2.552 8.432-.128 1.768.056 3.512.232 5.28.096.976.104 2.208-.68 2.848-.68.576-1.808.632-2.944.712-5.576-.024-19.176 0-24.416-3.568l-.032-.024c-7.624-4.648-11.704-15.144-7.176-23.296 1.464-2.768 4.16-4.568 7.232-5.248 3.952-.904 8.304-.232 11.832 1.616 1.44.728 3.16 1.688 4.472 2.792 2.6 2.272 4.824 4.632 8.232 5.36 1.568.448 3.2.384 4.768.704 2.936.704 2.2 2.376 1.024 4.376z"/></g></svg>
"""#

struct Payment: Decodable {
    struct Customer: Decodable { let email: String? }
    let total_amount: Int, currency: String, customer: Customer?
}
struct Payout: Decodable { let amount: Int, currency: String, status: String, created_at: String }
struct Entry: Decodable { let usd_equivalent_amount: Int, amount: Int, currency: String, is_credit: Bool, event_type: String }
struct Page<T: Decodable>: Decodable { let items: [T] }

let us = Locale(identifier: "en_US")
func money(_ amount: Int, _ code: String) -> String {
    let zero = ["BIF", "CLP", "DJF", "GNF", "JPY", "KMF", "KRW", "MGA", "PYG", "RWF", "UGX", "VND", "VUV", "XAF", "XOF", "XPF"]
    let digits = zero.contains(code) ? 0 : ["BHD", "JOD", "KWD", "OMR", "TND"].contains(code) ? 3 : 2
    let value = Double(amount) / pow(10, Double(digits))
    return "\(code) " + value.formatted(.number.precision(.fractionLength(digits)).locale(us))
}
func joined(_ sums: [String: Int]) -> String {
    sums.isEmpty ? "—" : sums.sorted { $0.key < $1.key }.map { money($0.value, $0.key) }.joined(separator: " · ")
}

func nextPayout() -> String {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    let f = DateFormatter()
    f.locale = us; f.calendar = cal; f.timeZone = cal.timeZone
    let holidays = ["2027-01-01", "2027-01-18", "2027-02-15", "2027-05-31", "2027-07-05", "2027-09-06", "2027-10-11", "2027-11-11", "2027-11-25"]
    let today = cal.startOfDay(for: Date())
    var parts = cal.dateComponents([.year, .month], from: today)
    let month = parts.month!
    for offset in -1...2 {
        for day in payoutDays {
            parts.month = month + offset; parts.day = day
            var d = cal.date(from: parts)!
            f.dateFormat = "yyyy-MM-dd"
            while cal.isDateInWeekend(d) || holidays.contains(f.string(from: d)) { d = cal.date(byAdding: .day, value: 1, to: d)! }
            f.dateFormat = "d MMM yyyy"
            if d >= today { return f.string(from: d) }
        }
    }
    return "—"
}

func apiKey() -> String {
    let p = Process(), pipe = Pipe()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/security")
    p.arguments = ["find-generic-password", "-s", "dodo-api-key", "-w"]
    p.standardOutput = pipe
    try? p.run()
    return String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
}
func get<T: Decodable>(_ path: String) async throws -> [T] {
    let key = apiKey()
    let host = key.hasPrefix("dodo_test_") ? "test" : "live"
    var request = URLRequest(url: URL(string: "https://\(host).dodopayments.com/" + path)!)
    request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
    let (data, response) = try await URLSession.shared.data(for: request)
    guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
    return try JSONDecoder().decode(Page<T>.self, from: data).items
}
func getAll<T: Decodable>(_ path: String) async throws -> [T] {
    var all: [T] = [], page = 0
    while true {
        let batch: [T] = try await get("\(path)&page_size=100&page_number=\(page)")
        all += batch
        if batch.count < 100 { return all }
        page += 1
    }
}

@MainActor final class Store: ObservableObject {
    @Published var today = "Loading…"
    @Published var count = 0
    @Published var recent: [Payment] = []
    @Published var payout: Payout?
    @Published var gross = "—"
    @Published var net = "—"
    @Published var profit = "—"
    @Published var balance = "—"
    @Published var toast: String?
    @Published var updated = "Not refreshed yet"
    @Published var busy = false

    func refresh(manual: Bool = false) async {
        if busy { return }
        busy = true
        var ok = true
        if manual { toast = "Refreshing…" }
        let since = ISO8601DateFormatter().string(from: Calendar.current.startOfDay(for: Date()))
        do {
            let sales: [Payment] = try await getAll("payments?status=succeeded&created_at_gte=\(since)")
            var sums: [String: Int] = [:]
            for p in sales { sums[p.currency, default: 0] += p.total_amount }
            today = sums.isEmpty ? "No sales yet" : joined(sums)
            count = sales.count
            recent = try await get("payments?status=succeeded&page_size=4")
            let payouts: [Payout] = try await get("payouts?page_size=10")
            payout = payouts.max { $0.created_at < $1.created_at }
            let time = Date().formatted(Date.FormatStyle(date: .omitted, time: .shortened))
            updated = "Last refreshed \(time)"
        } catch {
            ok = false
            updated = "⚠️ Couldn’t refresh"
            if today == "Loading…" { today = "No data" }
        }
        if let all: [Entry] = try? await getAll("balances/ledger?limit=100") {
            func total(_ include: (String) -> Bool) -> Int {
                all.filter { include($0.event_type) }.reduce(0) { $0 + ($1.is_credit ? 1 : -1) * $1.usd_equivalent_amount }
            }
            let moves = ["payout", "payout_reversal", "reserve_hold", "reserve_release", "opening_balance", "currency_conversion"]
            let sold = total { $0 == "payment" }
            let kept = total { !moves.contains($0) }
            gross = money(sold, "USD")
            net = money(kept, "USD")
            profit = sold > 0 ? "\(Int((Double(kept) / Double(sold) * 100).rounded()))%" : "—"
            var wallets: [String: Int] = [:]
            for e in all where ["USD", "GBP", "EUR"].contains(e.currency) { wallets[e.currency, default: 0] += e.is_credit ? e.amount : -e.amount }
            balance = joined(wallets.filter { $0.value != 0 })
        } else { ok = false }
        busy = false
        if manual {
            toast = ok ? "Refreshed" : "Couldn’t refresh"
            try? await Task.sleep(for: .seconds(2))
            toast = nil
        }
    }
}

struct Card: View {
    @StateObject var store = Store()
    @State var open = false
    @State var grab: CGSize?
    @State var anchor = Alignment.topLeading
    @State var home: CGPoint?
    let timer = Timer.publish(every: 300, on: .main, in: .common).autoconnect()
    let logo = NSImage(data: Data(logoSVG.utf8))

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 40, style: .continuous)
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if let logo {
                    Button { NSWorkspace.shared.open(URL(string: "https://app.dodopayments.com")!) } label: {
                        Image(nsImage: logo).resizable().frame(width: 40, height: 40).contentShape(Circle())
                    }.buttonStyle(.plain).help("Open Dodo dashboard")
                }
                Spacer()
                if open {
                    Button { Task { await store.refresh(manual: true) } } label: {
                        Image(systemName: "arrow.clockwise").font(.system(size: 16, weight: .semibold))
                            .frame(width: 28, height: 28).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }
            if !open { Spacer(minLength: 0) }
            Text("Today’s sales").font(.system(size: 12)).opacity(0.85)
            Text(store.today).font(.system(size: 23, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.5)
            Text("Payments today: \(store.count)").font(.system(size: 12, design: .rounded))
            if open { details.transition(.opacity.combined(with: .scale(scale: 0.9, anchor: .top))) }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(width: open ? 320 : 180, height: open ? 470 : 180, alignment: .topLeading)
        .overlay(alignment: .top) {
            if open, let message = store.toast {
                Text(message).font(.system(size: 12, weight: .semibold))
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .glassEffect(.regular, in: Capsule())
                    .padding(.top, 24).transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeOut(duration: 0.25), value: store.toast)
        .clipShape(shape)
        .glassEffect(.clear.tint(.black.opacity(0.15)), in: shape)
        .overlay(shape.strokeBorder(LinearGradient(
            colors: [.white.opacity(0.75), .white.opacity(0.1), .white.opacity(0.5)],
            startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.2))
        .contentShape(shape)
        .onTapGesture { toggle() }
        .gesture(DragGesture(minimumDistance: 4)
            .onChanged { _ in
                let mouse = NSEvent.mouseLocation
                if grab == nil { grab = CGSize(width: mouse.x - window.frame.minX, height: mouse.y - window.frame.maxY) }
                window.setFrameTopLeftPoint(NSPoint(x: mouse.x - grab!.width, y: mouse.y - grab!.height))
            }
            .onEnded { _ in
                grab = nil
                home = nil
                save()
            })
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: anchor)
        .task { await store.refresh() }
        .onReceive(timer) { _ in Task { await store.refresh() } }
    }

    // Where the small card sits on screen, for the current anchor
    func smallCard() -> CGRect {
        let f = window.frame
        let right = anchor == .topTrailing || anchor == .bottomTrailing
        let bottom = anchor == .bottomLeading || anchor == .bottomTrailing
        return CGRect(x: right ? f.maxX - 190 : f.minX + 10, y: bottom ? f.minY + 10 : f.maxY - 190, width: 180, height: 180)
    }
    func save() {
        let c = smallCard()
        UserDefaults.standard.set(NSStringFromPoint(NSPoint(x: c.minX - 10, y: c.maxY + 10)), forKey: "spot")
    }
    // Move the invisible window so the small card lands at this spot
    func place(_ origin: CGPoint) {
        let size = window.frame.size
        let right = anchor == .topTrailing || anchor == .bottomTrailing
        let bottom = anchor == .bottomLeading || anchor == .bottomTrailing
        window.setFrameOrigin(NSPoint(x: right ? origin.x + 190 - size.width : origin.x - 10,
                                      y: bottom ? origin.y - 10 : origin.y + 190 - size.height))
    }
    func toggle() {
        let spring = Animation.spring(response: 0.45, dampingFraction: 0.75)
        if open {
            withAnimation(spring) { open = false } completion: {
                if !open, let spot = home { place(spot); home = nil }
            }
            return
        }
        let card = smallCard()
        let area = (window.screen ?? NSScreen.main!).visibleFrame
        let right = card.midX > area.midX, bottom = card.midY < area.midY
        anchor = right ? (bottom ? .bottomTrailing : .topTrailing) : (bottom ? .bottomLeading : .topLeading)
        home = card.origin
        place(card.origin)
        // Nudge inwards if the big card would still cross a screen edge
        var f = window.frame
        f.origin.x = min(max(f.minX, area.minX - 10), area.maxX + 10 - f.width)
        f.origin.y = min(max(f.minY, area.minY - 10), area.maxY + 10 - f.height)
        window.setFrame(f, display: true)
        DispatchQueue.main.async { withAnimation(spring) { open = true } }
    }

    func heading(_ text: String) -> some View {
        Text(text).font(.system(size: 12, weight: .semibold)).padding(.top, 10)
    }
    func row(_ left: String, _ right: String) -> some View {
        HStack { Text(left).lineLimit(1).truncationMode(.middle); Spacer(); Text(right).fontWeight(.semibold).fontDesign(.rounded).lineLimit(1).fixedSize() }
    }

    var details: some View {
        VStack(alignment: .leading, spacing: 6) {
            heading("Latest payout")
            if let p = store.payout {
                row(p.status.replacingOccurrences(of: "_", with: " ").capitalized + " · " + String(p.created_at.prefix(10)), money(p.amount, p.currency))
            } else {
                Text("None yet")
            }
            row("Next payout", nextPayout())
            row("Balance so far", store.balance)
            heading("Revenue")
            row("Gross volume", store.gross)
            row("Net volume", store.net)
            row("Profit", store.profit)
            heading("Recent buyers")
            ForEach(Array(store.recent.enumerated()), id: \.offset) { _, p in
                row(p.customer?.email ?? "unknown", money(p.total_amount, p.currency))
            }
            Spacer(minLength: 0)
            Text(store.updated).font(.system(size: 10)).opacity(0.7).frame(maxWidth: .infinity)
        }
        .font(.system(size: 12))
    }
}

final class ClickView<V: View>: NSHostingView<V> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let screen = NSScreen.main!.visibleFrame
let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 340, height: 490), styleMask: .borderless, backing: .buffered, defer: false)
window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
window.collectionBehavior = [.canJoinAllSpaces, .stationary]
window.isOpaque = false
window.backgroundColor = .clear
window.hasShadow = false
let saved = UserDefaults.standard.string(forKey: "spot").map { NSPointFromString($0) }
window.setFrameTopLeftPoint(saved ?? NSPoint(x: screen.minX + 30, y: screen.maxY - 10))
window.contentView = ClickView(rootView: Card())
window.orderFrontRegardless()
app.run()
SWIFT
sed -i '' "s/__DAYS__/$days/" "$dir/DodoWidget.swift"

echo "Building (about a minute)…"
swiftc "$dir/DodoWidget.swift" -o "$dir/DodoWidget.new" || { echo "Build failed."; exit 1; }
mv "$dir/DodoWidget.new" "$dir/DodoWidget"
cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
  <key>Label</key><string>com.dodo.widget</string>
  <key>ProgramArguments</key><array><string>$dir/DodoWidget</string></array>
  <key>RunAtLoad</key><true/>
</dict></plist>
PLIST
launchctl bootout "gui/$(id -u)/com.dodo.widget" 2>/dev/null; sleep 1
launchctl bootstrap "gui/$(id -u)" "$plist" && echo "Done. Your widget is on the desktop."