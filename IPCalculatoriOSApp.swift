import SwiftUI
import UIKit

@main
struct IPCalculatoriOSApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct SubnetResult {
    let address: String
    let prefix: Int
    let mask: String
    let wildcard: String
    let network: String
    let broadcast: String
    let firstHost: String
    let lastHost: String
    let totalAddresses: UInt64
    let usableHosts: UInt64
    let binaryMask: String
}

struct ContentView: View {
    @State private var ipAddress = "192.168.1.10"
    @State private var prefixText = "24"
    @State private var result: SubnetResult?
    @State private var errorMessage: String?
    @State private var copied = false

    private let commonPrefixes = [8, 16, 24, 25, 26, 27, 28, 29, 30, 31, 32]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    inputCard
                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4)
                    }
                    if let result {
                        resultSection(result)
                    } else {
                        emptyState
                    }
                    footer
                }
                .padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("IP Calculator")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(.blue)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: "network")
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 3) {
                    Text("IPv4 Subnet Calculator")
                        .font(.title3.bold())
                    Text("Calculate network details instantly")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Text("Enter an IPv4 address and CIDR prefix to calculate its subnet information.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("IP ADDRESS")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            TextField("e.g. 192.168.1.10", text: $ipAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.numbersAndPunctuation)
                .font(.system(.body, design: .monospaced))
                .padding(13)
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            Text("CIDR PREFIX")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            HStack {
                Text("/")
                    .font(.title2.bold())
                    .foregroundStyle(.secondary)
                TextField("24", text: $prefixText)
                    .keyboardType(.numberPad)
                    .font(.system(.title3, design: .monospaced, weight: .semibold))
                Spacer()
                Text("0 – 32")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(13)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(commonPrefixes, id: \.self) { prefix in
                        Button("/\(prefix)") {
                            prefixText = String(prefix)
                            calculate()
                        }
                        .font(.caption.monospaced().weight(.medium))
                        .buttonStyle(.bordered)
                        .tint(prefixText == String(prefix) ? .blue : .secondary)
                    }
                }
            }

            Button(action: calculate) {
                Label("Calculate Subnet", systemImage: "equal.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "calculator")
                .font(.system(size: 34))
                .foregroundStyle(.tertiary)
            Text("Subnet results will appear here")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    private func resultSection(_ value: SubnetResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("CALCULATION RESULTS")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    UIPasteboard.general.string = summary(value)
                    copied = true
                } label: {
                    Label(copied ? "Copied" : "Copy all", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.caption.weight(.semibold))
                }
            }

            VStack(spacing: 0) {
                resultRow("Network address", value.network, highlight: true)
                resultRow("Broadcast address", value.broadcast)
                resultRow("Subnet mask", value.mask)
                resultRow("Wildcard mask", value.wildcard)
                resultRow("First usable host", value.firstHost)
                resultRow("Last usable host", value.lastHost)
                resultRow("IP address", value.address)
                resultRow("CIDR prefix", "/\(value.prefix)")
                resultRow("Total addresses", value.totalAddresses.formatted())
                resultRow("Usable host addresses", value.usableHosts.formatted(), highlight: true)
            }
            .padding(.horizontal, 14)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 8) {
                Text("SUBNET MASK IN BINARY")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Text(value.binaryMask)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .lineSpacing(5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private func resultRow(_ title: String, _ value: String, highlight: Bool = false) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.system(.subheadline, design: .monospaced, weight: highlight ? .bold : .medium))
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
                .foregroundStyle(highlight ? Color.blue : Color.primary)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Divider().opacity(0.65)
        }
    }

    private var footer: some View {
        Text("Supports CIDR prefixes from /0 to /32 • IPv4")
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }

    private func calculate() {
        copied = false
        errorMessage = nil
        guard let prefix = Int(prefixText.trimmingCharacters(in: .whitespaces)), (0...32).contains(prefix) else {
            result = nil
            errorMessage = "CIDR prefix must be a number from 0 to 32."
            return
        }
        guard let ip = parseIPv4(ipAddress) else {
            result = nil
            errorMessage = "Enter a valid IPv4 address, for example 192.168.1.10."
            return
        }

        let hostBits = 32 - prefix
        let total = UInt64(1) << hostBits
        let mask: UInt32 = prefix == 0 ? 0 : (UInt32.max << hostBits)
        let network = ip & mask
        let broadcast = network | ~mask
        let wildcard = ~mask

        let first: UInt32
        let last: UInt32
        let usable: UInt64
        if prefix == 32 {
            first = network
            last = network
            usable = 1
        } else if prefix == 31 {
            first = network
            last = broadcast
            usable = 2
        } else {
            first = network &+ 1
            last = broadcast &- 1
            usable = total - 2
        }

        result = SubnetResult(
            address: formatIPv4(ip),
            prefix: prefix,
            mask: formatIPv4(mask),
            wildcard: formatIPv4(wildcard),
            network: formatIPv4(network),
            broadcast: formatIPv4(broadcast),
            firstHost: formatIPv4(first),
            lastHost: formatIPv4(last),
            totalAddresses: total,
            usableHosts: usable,
            binaryMask: (0..<4).map { index in
                let shift = 24 - (index * 8)
                return String((mask >> shift) & 255, radix: 2).leftPadded(to: 8, with: "0")
            }.joined(separator: " . ")
        )
    }

    private func parseIPv4(_ value: String) -> UInt32? {
        let parts = value.trimmingCharacters(in: .whitespaces).split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return nil }
        var result: UInt32 = 0
        for part in parts {
            guard !part.isEmpty, part.allSatisfy(\.isNumber), let octet = UInt32(part), octet <= 255 else { return nil }
            result = (result << 8) | octet
        }
        return result
    }

    private func formatIPv4(_ value: UInt32) -> String {
        (0..<4).map { index in
            String((value >> (24 - index * 8)) & 255)
        }.joined(separator: ".")
    }

    private func summary(_ value: SubnetResult) -> String {
        """
        IPv4 Subnet Calculation
        IP Address: \(value.address)/\(value.prefix)
        Network: \(value.network)
        Broadcast: \(value.broadcast)
        Subnet Mask: \(value.mask)
        Wildcard Mask: \(value.wildcard)
        First Usable Host: \(value.firstHost)
        Last Usable Host: \(value.lastHost)
        Total Addresses: \(value.totalAddresses)
        Usable Hosts: \(value.usableHosts)
        """
    }
}

private extension String {
    func leftPadded(to length: Int, with character: Character) -> String {
        String(repeating: character, count: max(0, length - count)) + self
    }
}
