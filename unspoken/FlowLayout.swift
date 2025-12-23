// FlowLayout.swift
import SwiftUI

// Простой потоковый лэйаут: размещает сабвью по строкам с переносом.
struct FlowLayout: Layout {
    var alignment: HorizontalAlignment = .leading
    var spacingX: CGFloat = 8
    var spacingY: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var width: CGFloat = 0
        var height: CGFloat = 0

        var currentLineWidth: CGFloat = 0
        var currentLineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentLineWidth + size.width + (currentLineWidth == 0 ? 0 : spacingX) > maxWidth {
                // перенос строки
                width = max(width, currentLineWidth)
                height += currentLineHeight + (height == 0 ? 0 : spacingY)
                currentLineWidth = size.width
                currentLineHeight = size.height
            } else {
                currentLineWidth += (currentLineWidth == 0 ? 0 : spacingX) + size.width
                currentLineHeight = max(currentLineHeight, size.height)
            }
        }

        // последняя строка
        width = max(width, currentLineWidth)
        height += currentLineHeight

        // Если нет ограничения по ширине, ширина равна суммарной ширине строк
        let resolvedWidth = proposal.width ?? width
        return CGSize(width: resolvedWidth, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        let x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY

        var currentLineWidth: CGFloat = 0
        var currentLineHeight: CGFloat = 0
        var lineSubviews: [(LayoutSubview, CGSize)] = []

        func flushLine() {
            // Горизонтальное выравнивание по alignment
            var startX = x
            if alignment == .center {
                let lineWidth = currentLineWidth
                startX = x + (maxWidth - lineWidth) / 2
            } else if alignment == .trailing {
                let lineWidth = currentLineWidth
                startX = x + (maxWidth - lineWidth)
            }

            var cursorX = startX
            for (subview, size) in lineSubviews {
                subview.place(
                    at: CGPoint(x: cursorX + size.width / 2, y: y + currentLineHeight / 2),
                    anchor: UnitPoint.center,
                    proposal: ProposedViewSize(size)
                )
                cursorX += size.width + spacingX
            }
        }

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let needsWrap = (currentLineWidth > 0 && currentLineWidth + spacingX + size.width > maxWidth)
                || (currentLineWidth == 0 && size.width > maxWidth) // на случай очень широкого элемента

            if needsWrap {
                flushLine()
                y += currentLineHeight + spacingY
                currentLineWidth = 0
                currentLineHeight = 0
                lineSubviews.removeAll()
            }

            let advance = (currentLineWidth == 0 ? 0 : spacingX) + size.width
            currentLineWidth += advance
            currentLineHeight = max(currentLineHeight, size.height)
            lineSubviews.append((subview, size))
        }

        if !lineSubviews.isEmpty {
            flushLine()
        }
    }
}
