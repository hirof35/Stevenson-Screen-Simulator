import SwiftUI
import Charts

struct SimPoint: Identifiable {
    let id = UUID()
    let hour: Double
    let ambient: Double
    let boxTemp: Double
    let rawTemp: Double
    let solar: Double
}

struct ContentView: View {
    @State private var solarPeak: Double = 800
    @State private var windBase: Double = 2.0
    @State private var tempAmp: Double = 6.0
    @State private var currentHour: Double = 12.0
    @State private var isPlaying: Bool = true

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    private var series: [SimPoint] {
        simulate24h(solarPeak: solarPeak, windBase: windBase, tempAmp: tempAmp)
    }

    private var activePoint: SimPoint {
        series.min(by: { abs($0.hour - currentHour) < abs($1.hour - currentHour) })
            ?? SimPoint(hour: 0, ambient: 20, boxTemp: 20, rawTemp: 20, solar: 0)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("百葉箱シミュレーター")
                    .font(.title2.bold())

                // 現在値カード
                HStack(spacing: 12) {
                    statCard("外気温", value: activePoint.ambient, color: .cyan)
                    statCard("百葉箱内", value: activePoint.boxTemp, color: .green)
                    statCard("直射日光下", value: activePoint.rawTemp, color: .orange)
                }

                // リアルタイムグラフ
                Chart {
                    ForEach(series) { p in
                        AreaMark(
                            x: .value("時刻", p.hour),
                            yStart: .value("日射基準", 0),
                            yEnd: .value("日射", p.solar / 24.0) // 0〜50℃スケールに投影
                        )
                        .foregroundStyle(.yellow.opacity(0.14))

                        LineMark(
                            x: .value("時刻", p.hour),
                            y: .value("温度", p.rawTemp),
                            series: .value("種別", "直射日光下")
                        )
                        .foregroundStyle(.orange)

                        LineMark(
                            x: .value("時刻", p.hour),
                            y: .value("温度", p.ambient),
                            series: .value("種別", "外気温")
                        )
                        .foregroundStyle(.cyan)

                        LineMark(
                            x: .value("時刻", p.hour),
                            y: .value("温度", p.boxTemp),
                            series: .value("種別", "百葉箱内")
                        )
                        .foregroundStyle(.green)
                        .lineStyle(StrokeStyle(lineWidth: 3))
                    }

                    RuleMark(x: .value("現在時刻", currentHour))
                        .foregroundStyle(.primary.opacity(0.5))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                }
                .chartYScale(domain: 0...50)
                .chartXScale(domain: 0...24)
                .frame(height: 280)
                .padding()
                .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))

                // パラメータ操作
                GroupBox("気象条件コントロール") {
                    VStack(spacing: 12) {
                        sliderRow("日射ピーク", value: $solarPeak, range: 0...1200, unit: "W/m²")
                        sliderRow("平均風速", value: $windBase, range: 0...8, unit: "m/s")
                        sliderRow("気温振幅", value: $tempAmp, range: 0...14, unit: "℃")
                        sliderRow("再生時刻", value: $currentHour, range: 0...24, unit: "h")

                        HStack {
                            Button(isPlaying ? "一時停止" : "再生") {
                                isPlaying.toggle()
                            }
                            .buttonStyle(.borderedProminent)

                            Button("無風テスト") {
                                windBase = 0.0
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }
            .padding()
        }
        .onReceive(timer) { _ in
            guard isPlaying else { return }
            currentHour = (currentHour + 0.15).truncatingRemainder(dividingBy: 24.0)
        }
    }

    private func statCard(_ title: String, value: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(String(format: "%.1f℃", value))
                .font(.headline.monospacedDigit())
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
    }

    private func sliderRow(_ label: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label)
                Spacer()
                Text(String(format: "%.1f %@", value.wrappedValue, unit))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
            Slider(value: value, in: range)
        }
    }

    private func weatherAt(hour: Double, solarPeak: Double, windBase: Double, tempAmp: Double)
        -> (ambient: Double, solar: Double, wind: Double)
    {
        let ambient = 20.0 + tempAmp * sin((hour - 8.0) * .pi / 12.0)
        let solar = (hour >= 6 && hour <= 18) ? solarPeak * sin((hour - 6.0) * .pi / 12.0) : 0.0
        let wind = max(0.0, windBase + 1.0 * cos((hour - 15.0) * .pi / 12.0))
        return (ambient, solar, wind)
    }

    private func simulate24h(solarPeak: Double, windBase: Double, tempAmp: Double) -> [SimPoint] {
        let dt = 0.25
        var boxTemp = weatherAt(hour: 0, solarPeak: solarPeak, windBase: windBase, tempAmp: tempAmp).ambient
        var rawTemp = boxTemp
        var result: [SimPoint] = []

        var h = 0.0
        while h <= 24.0 {
            let w = weatherAt(hour: h, solarPeak: solarPeak, windBase: windBase, tempAmp: tempAmp)
            let rawTarget = w.ambient + (0.015 * w.solar) / (1.0 + 0.5 * w.wind)
            rawTemp += (rawTarget - rawTemp) * (dt / 0.15)

            let ventilation = 1.2 + 0.8 * w.wind
            let boxTarget = w.ambient + (0.0008 * w.solar) / ventilation
            let timeConstant = 0.6 / (1.0 + 0.3 * w.wind)
            boxTemp += (boxTarget - boxTemp) * (dt / timeConstant)

            result.append(SimPoint(hour: h, ambient: w.ambient, boxTemp: boxTemp, rawTemp: rawTemp, solar: w.solar))
            h += dt
        }
        return result
    }
}
