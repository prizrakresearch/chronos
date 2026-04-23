import SwiftUI

struct MonitorView2: View {

    let availableWidth: CGFloat   // injected from parent

    private let columns = 7
    private let spacing: CGFloat = 8
    private let horizontalPadding: CGFloat = 10
    private let heightRatio: CGFloat = 0.5

    var body: some View {

        // ✅ IMPORTANT: width passed here must be CONTENT width
        let metrics = GridMetrics(
            screenWidth: availableWidth,
            columns: columns,
            horizontalPadding: horizontalPadding,
            spacing: spacing,
            heightRatio: heightRatio
        )

        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {

                HStack(alignment: .top, spacing: spacing) {

                    DashboardBox(
                        width: metrics.width(span: 1),
                        height: metrics.height(span: 2)
                    ) {
                        accountContent
                    }

                    ForEach(0..<6, id: \.self) { _ in
                        DashboardBox(
                            width: metrics.boxWidth,
                            height: metrics.boxHeight
                        ) {
                            metric(
                                title: "Metric",
                                value: "Value",
                                color: .orange
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.top, 10)
        }
        .background(Color.black)
    }

    // MARK: - Content

    private var accountContent: some View {
        VStack(alignment: .leading, spacing: 20) {

            VStack(alignment: .leading) {
                Text("Account Value")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text("₹10,000 / $100")
                    .font(.title3)
                    .foregroundColor(ChronosColor.grey2)
                Text("Daily Chg (%): +1.5648%")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.bottom, 12)

            VStack(alignment: .leading) {
                Text("Net P&L")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text("+₹1,000 / +$10")
                    .font(.title3)
                    .foregroundColor(ChronosColor.grey2)
                Text("P&L (%): +1.0000%")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.bottom, 12)

            VStack(alignment: .leading) {
                Text("Current Trade P&L")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text("+₹111 / +$11.1")
                    .font(.title3)
                    .foregroundColor(.green)
                Text("P&L (%): +0.1110%")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }

    private func metric(
        title: String,
        value: String,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text(value)
                .font(.title3)
                .foregroundColor(color)
        }
    }
}

struct DashboardBox<Content: View>: View {

    let width: CGFloat
    let height: CGFloat
    let content: Content

    init(
        width: CGFloat,
        height: CGFloat,
        @ViewBuilder content: () -> Content
    ) {
        self.width = width
        self.height = height
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading) {
            content
            Spacer()
        }
        .padding(15)
        .frame(width: width, height: height, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(ChronosColor.background1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}


struct GridMetrics {

    let screenWidth: CGFloat
    let columns: Int
    let horizontalPadding: CGFloat
    let spacing: CGFloat
    let heightRatio: CGFloat

    var boxWidth: CGFloat {
        let usable =
            screenWidth
            - (horizontalPadding * 2)
            - (spacing * CGFloat(columns - 1))

        return usable / CGFloat(columns)
    }

    var boxHeight: CGFloat {
        boxWidth * heightRatio
    }

    func width(span: Int) -> CGFloat {
        (boxWidth * CGFloat(span))
        + (spacing * CGFloat(span - 1))
    }

    func height(span: Int = 1) -> CGFloat {
        boxHeight * CGFloat(span)
        + (spacing * CGFloat(span - 1))
    }
}

#Preview {
    MiddleContentView()
}
