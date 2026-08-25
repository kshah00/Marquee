//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import CollectionHStack
import SwiftUI

/// The "Continue Watching" row.
///
/// Renders `ContinueWatchingCard`s rather than generic posters so that tapping
/// artwork resumes playback in one tap instead of routing to item detail.
struct ResumeGroup: ContentGroup {

    let id: String = "continue-watching"
    let library: ResumeItemsLibrary
    let viewModel: PagingLibraryViewModel<ResumeItemsLibrary>

    var displayTitle: String {
        library.parent.displayTitle
    }

    var _shouldBeResolved: Bool {
        viewModel.elements.isNotEmpty
    }

    init(library: ResumeItemsLibrary) {
        self.library = library
        self.viewModel = .init(library: library, pageSize: 20)
    }

    @ViewBuilder
    func body(with viewModel: PagingLibraryViewModel<ResumeItemsLibrary>) -> some View {
        ResumeGroupSection(viewModel: viewModel)
            .withViewContext(.isInResume)
    }
}

private struct ResumeGroupSection: View {

    @ObservedObject
    var viewModel: PagingLibraryViewModel<ResumeItemsLibrary>

    @Router
    private var router

    private var layout: CollectionHStackLayout {
        if UIDevice.isPad {
            .minimumWidth(columnWidth: 340, rows: 1)
        } else {
            .grid(columns: 1.2, rows: 1, columnTrailingInset: 0)
        }
    }

    private func routeToLibrary() {
        router.route(to: .library(library: viewModel.library))
    }

    @ViewBuilder
    private var header: some View {
        Button(action: routeToLibrary) {
            HStack(spacing: 3) {
                Text(viewModel.library.parent.displayTitle)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Image(systemName: "chevron.forward")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(.primary, .secondary)
        .accessibilityAction(named: Text(L10n.openLibrary), routeToLibrary)
    }

    var body: some View {
        if viewModel.elements.isNotEmpty {
            ContentGroupSection {
                CollectionHStack(
                    uniqueElements: viewModel.elements.elements,
                    layout: layout
                ) { item in
                    ContinueWatchingCard(item: item)
                }
                .clipsToBounds(false)
                .insets(horizontal: EdgeInsets.edgePadding)
                .itemSpacing(PosterHStackMetrics.itemSpacing)
                .scrollBehavior(.continuousLeadingEdge)
            } header: {
                header
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .edgePadding(.horizontal)
                    .accessibilityAddTraits(.isHeader)
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(viewModel.library.parent.displayTitle)
        }
    }
}
