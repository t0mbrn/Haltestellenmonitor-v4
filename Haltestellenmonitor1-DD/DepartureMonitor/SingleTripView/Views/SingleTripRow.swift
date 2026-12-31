//
//  SingleTripRow.swift
//  Haltestellenmonitor1-DD
//
//  Created by Peter Lohse on 21.04.23.
//

import SwiftUI
import HaltestellenmonitorKit

struct SingleTripRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var stopSequenceItem: StopSequenceItem

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(stopSequenceItem.name)
                    .font(.headline)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 1)
                Spacer()
                if stopSequenceItem.properties.platfromName != nil || stopSequenceItem.properties.plannedPlatformName != nil {
                    Text(stopSequenceItem.getPlatform())
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                }
            }
            HStack {
                Text("\(stopSequenceItem.getScheduledTime()) Uhr")
                    .accessibilityLabel("Geplante Abfahrt: \(stopSequenceItem.getScheduledTime()) Uhr")
                if stopSequenceItem.getTimeDifference() > 0 {
                    Text("+\(stopSequenceItem.getTimeDifference())")
                        .foregroundColor(Color.red)
                } else if stopSequenceItem.getTimeDifference() < 0 {
                    Text("\(stopSequenceItem.getTimeDifference())")
                        .foregroundColor(Color.green)
                }
                Spacer()
                Text("\(stopSequenceItem.getRealTime()) Uhr")
                    .accessibilityLabel("Erwartete Abfahrt: \(stopSequenceItem.getRealTime()) Uhr")
            }
            .font(.subheadline)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .combine)
    }
}

/*struct SingleTripRow_Previews: PreviewProvider {
    static var previews: some View {
        SingleTripRow(tripStop: singleTripTmp.Stops[0])
    }
}*/
