//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import Defaults
import FactoryKit
import JellyfinAPI
import SwiftUI

/// A resume-focused card for the "Continue Watching" row.
///
/// Unlike `PosterButton`, tapping the artwork resumes playback directly at the
/// saved position rather than routing to the item detail view. The title block
/// remains a separate tap target that routes to the item.
struct ContinueWatchingCard: View {

    @Default(.accentColor)
    private var accentColor

    @Injected(\.currentUserSession)
    private var userSession

    @Namespace
    private var namespace

    @Router
    private var router

    let item: BaseItemDto

    private var progress: Double {
        item.progressPercentage ?? 0
    }

    /// e.g. "23 min left"
    private var remainingLabel: String? {
        item.progressLabel
    }

    private var title: String {
        item.seriesName ?? item.displayTitle
    }

    private var subtitle: String? {
        guard item.type == .episode else {
            return item.subtitle
        }

        let parts = [item.seasonEpisodeLabel, item.displayTitle].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private func resume() {
        guard let provider = item.getPlaybackItemProvider(userSession: userSession) else {
            return
        }

        let queue: (any MediaPlayerQueue)? = item.type == .episode
            ? EpisodeMediaPlayerQueue(episode: item)
            : nil

        router.route(
            to: .videoPlayer(
                provider: provider,
                queue: queue
            )
        )
    }

    private func routeToItem() {
        router.route(to: .item(item: item), in: namespace)
    }

    // MARK: - artwork

    @ViewBuilder
    private var playBadge: some View {
        Image(systemName: "play.fill")
            .font(.body)
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .backport
            .glassEffect(.regular, in: .circle)
            .subtleShadow()
    }

    @ViewBuilder
    private var progressBar: some View {
        ProgressView(value: progress)
            .progressViewStyle(.playback)
            .foregroundStyle(accentColor)
            .frame(height: 4)
    }

    @ViewBuilder
    private var artwork: some View {
        ImageView(
            item.landscapeImageSources(
                environment: .init(maxWidth: 600)
            )
        )
        .failure {
            SystemImageContentView(systemName: item.systemImage)
        }
        .overlay(alignment: .center) {
            playBadge
        }
        .overlay(alignment: .bottom) {
            progressBar
        }
        .posterStyle(.landscape)
        .matchedTransitionSource(id: "item", in: namespace)
        .subtleShadow()
        .hoverEffect(.highlight)
    }

    // MARK: - label

    @ViewBuilder
    private var label: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.primary)
                .lineLimit(1)

            HStack(spacing: 4) {
                if let subtitle {
                    Text(subtitle)
                        .lineLimit(1)
                }

                if let remainingLabel {
                    if subtitle != nil {
                        Text(verbatim: "·")
                    }

                    Text(remainingLabel)
                        .foregroundStyle(accentColor)
                        .layoutPriority(1)
                        .lineLimit(1)
                }
            }
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: resume) {
                artwork
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(Text(L10n.play))

            Button(action: routeToItem) {
                label
            }
            .buttonStyle(.borderless)
        }
        .foregroundStyle(.primary, .secondary)
        .posterContextMenu(for: item) {
            artwork
                .frame(width: 300)
        }
        .accessibilityElement(children: .contain)
    }
}
