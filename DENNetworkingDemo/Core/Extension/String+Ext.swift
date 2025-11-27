//
//  String+Ext.swift
//  DENNetworkingDemo
//
//  Created by DENAZMI on 27/11/25.
//


import Foundation

extension String {
    func formatReleaseDate() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        guard let date = dateFormatter.date(from: self) else {
            return self
        }

        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none

        return dateFormatter.string(from: date)
    }
}