//
//  DepartureRowView.swift
//  Haltestellenmonitor1-DD
//
//  Created by Peter Lohse on 18.04.23.
//

import SwiftUI
import HaltestellenmonitorKit

struct DepartureRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var stopEvent: StopEvent

    var body: some View {
        HStack(alignment: .center) {
            Text(stopEvent.getIcon())
                .accessibilitySortPriority(2)
                .accessibilityLabel(stopEvent.getIconAccessabilityLabel())
            Spacer() // prevent shifiting if delayed
            VStack(alignment: .leading) {
                HStack {
                    Text(stopEvent.getName())
                        .font(.headline)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 1)
                        .accessibilitySortPriority(2)

                    if stopEvent.hasInfos() {
                        Spacer()
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                            .accessibilityLabel("Mit zusätzlichen Hinweisen")
                            .accessibilitySortPriority(-1)
                    }
                }
                HStack {
                    Text("\(stopEvent.getScheduledTime()) Uhr")
                        .accessibilityLabel("Geplant: \(stopEvent.getScheduledTime()) Uhr")
                    if stopEvent.getTimeDifference() > 0 {
                        Text("+\(stopEvent.getTimeDifference())")
                            .foregroundColor(Color.red)
                            .accessibilityLabel("+\(stopEvent.getTimeDifference()) Minuten")
                    } else if stopEvent.getTimeDifference() < 0 {
                        Text("\(stopEvent.getTimeDifference())")
                            .foregroundColor(Color.green)
                            .accessibilityLabel("\(stopEvent.getTimeDifference()) Minuten")

                    }
                    Spacer()
                    Text("\(stopEvent.getEstimatedTime()) Uhr")
                        .accessibilityLabel("Erwartet: \(stopEvent.getEstimatedTime()) Uhr")

                }
                .font(.subheadline)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

                HStack {
                    if stopEvent.location.properties?.platformName != nil || stopEvent.location.properties?.plannedPlatformName != nil {
                        Text(stopEvent.getPlatform())
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if stopEvent.isCancelled ?? false {
                        Text("Fahrt fällt aus")
                            .foregroundColor(Color.red)
                    } else {
                        // unchanged departures are not redrawn on refresh, so the countdown needs its own clock
                        TimelineView(.everyMinute) { context in
                            let minutes = stopEvent.getIn(date: context.date)
                            Text("in \(minutes) min")
                                .contentTransition(.numericText(value: Double(minutes)))
                                .animation(.default, value: minutes)
                                .accessibilityLabel("Abfahrt in \(minutes) min")
                        }
                        .accessibilitySortPriority(1)
                    }
                }
                .font(.subheadline)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            }
        }.accessibilityElement(children: .combine)
    }
}

/*struct DepartureRowView_Previews: PreviewProvider {
    static var previews: some View {
        DepartureRow(departure: departureM.Departures[4])
    }
}*/
