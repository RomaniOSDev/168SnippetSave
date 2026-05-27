//
//  CodeDiff.swift
//  168SnippetSave
//

import Foundation

struct DiffLine: Identifiable {
    let id = UUID()
    let lineNumber: Int?
    let leftText: String?
    let rightText: String?
    let status: DiffStatus
}

enum DiffStatus {
    case equal
    case changed
    case added
    case removed
}

enum CodeDiff {
    static func compare(left: String, right: String) -> [DiffLine] {
        let leftLines = left.components(separatedBy: .newlines)
        let rightLines = right.components(separatedBy: .newlines)
        let maxCount = max(leftLines.count, rightLines.count)
        var result: [DiffLine] = []

        for index in 0..<maxCount {
            let leftLine = index < leftLines.count ? leftLines[index] : nil
            let rightLine = index < rightLines.count ? rightLines[index] : nil
            let lineNum = index + 1

            if leftLine == rightLine {
                result.append(DiffLine(
                    lineNumber: lineNum,
                    leftText: leftLine,
                    rightText: rightLine,
                    status: .equal
                ))
            } else if leftLine == nil {
                result.append(DiffLine(lineNumber: lineNum, leftText: nil, rightText: rightLine, status: .added))
            } else if rightLine == nil {
                result.append(DiffLine(lineNumber: lineNum, leftText: leftLine, rightText: nil, status: .removed))
            } else {
                result.append(DiffLine(lineNumber: lineNum, leftText: leftLine, rightText: rightLine, status: .changed))
            }
        }
        return result
    }
}
