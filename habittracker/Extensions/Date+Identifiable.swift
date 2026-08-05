//
//  Date+Identifiable.swift
//  habittracker
//
//  Created by Marcus Obweger on 05.08.26.
//

import Foundation

extension Date: @retroactive Identifiable {
    public var id: TimeInterval { timeIntervalSince1970 }
}
