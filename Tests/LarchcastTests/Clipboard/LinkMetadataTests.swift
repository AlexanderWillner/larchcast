import Foundation
import Testing

@testable import Larchcast

struct LinkMetadataTests {
    private func metadata(_ html: String, base: String = "https://example.com/page") -> LinkMetadata {
        LinkMetadataParser.extractMetadata(from: html, baseURL: URL(string: base)!)
    }

    @Test func directImageLinksBypassHTMLParsing() {
        for path in ["avatar.png", "photo.JPG", "pic.webp?w=200", "art.gif"] {
            #expect(LinkMetadataParser.isDirectImageURL(URL(string: "https://example.com/\(path)")!))
        }
        #expect(!LinkMetadataParser.isDirectImageURL(URL(string: "https://example.com/article.html")!))
        #expect(!LinkMetadataParser.isDirectImageURL(URL(string: "https://example.com/swift")!))
    }

    @Test func openGraphTagsWinAndEntitiesDecode() {
        let html = """
            <!DOCTYPE html>
            <html><head>
            <title>Fallback title</title>
            <meta property="og:title" content="Swift &amp; Friends" />
            <meta property="og:description" content="The Swift repository" />
            <meta content="https://cdn.example.com/hero.jpg?a=1&amp;b=2" property="og:image" />
            </head></html>
            """
        let meta = metadata(html)
        #expect(meta.title == "Swift & Friends")
        #expect(meta.description == "The Swift repository")
        #expect(meta.imageURL == URL(string: "https://cdn.example.com/hero.jpg?a=1&b=2"))
    }

    @Test func twitterAndHTMLFallbacksFillMissingFields() {
        let twitter = metadata(
            """
            <head>
            <meta name="twitter:card" content="summary_large_image">
            <meta name="twitter:title" content="Twitter Title">
            <meta name="twitter:description" content="Twitter description">
            <meta name="twitter:image" content="https://cdn.example.com/twitter.jpg">
            </head>
            """)
        #expect(twitter.title == "Twitter Title")
        #expect(twitter.description == "Twitter description")
        #expect(twitter.imageURL == URL(string: "https://cdn.example.com/twitter.jpg"))

        let standard = metadata(
            """
            <head>
            <title>
                Documentation &amp; Guides
            </title>
            <meta name="description" content="Standard description">
            <link rel="image_src" href="/static/og.png">
            </head>
            """, base: "https://example.com/subfolder/page.html")
        #expect(standard.title == "Documentation & Guides")
        #expect(standard.description == "Standard description")
        #expect(standard.imageURL == URL(string: "https://example.com/static/og.png"))
    }

    @Test func attributeOrderAndSingleQuotesAreAccepted() {
        let inverted = metadata(
            "<meta content=\"https://cdn.example.com/inverted.png\" property=\"og:image\">")
        #expect(inverted.imageURL == URL(string: "https://cdn.example.com/inverted.png"))
        let single = metadata(
            "<meta property='og:image' content='https://cdn.example.com/single.png'>")
        #expect(single.imageURL == URL(string: "https://cdn.example.com/single.png"))
    }

    @Test func relativeImageURLsResolveAgainstTheDocument() {
        let base = "https://example.com/subfolder/page.html"
        #expect(
            metadata("<meta property=\"og:image\" content=\"/static/og.png\">", base: base).imageURL
                == URL(string: "https://example.com/static/og.png"))
        #expect(
            metadata(
                "<meta property=\"og:image\" content=\"images/thumb.png\">", base: base
            ).imageURL == URL(string: "https://example.com/subfolder/images/thumb.png"))
        #expect(
            metadata(
                "<meta property=\"og:image\" content=\"//assets.example.com/banner.jpg\">",
                base: base
            ).imageURL == URL(string: "https://assets.example.com/banner.jpg"))
    }

    @Test func commentsAndNonHTTPSchemesAreIgnored() {
        let html = """
            <head>
                <!-- <meta property="og:image" content="https://example.com/old.png"> -->
                <meta property="og:image" content="https://example.com/new.png">
            </head>
            """
        #expect(
            metadata(html).imageURL == URL(string: "https://example.com/new.png"))
        #expect(
            metadata("<meta property=\"og:image\" content=\"javascript:alert(1)\">").imageURL == nil)
    }

    @Test func clipboardLinkWebURLOnlyResolvesHTTPLinks() {
        let link = ClipboardItem(text: "https://github.com/swiftlang/swift", sourceBundleID: nil)
        #expect(link.webURL == URL(string: "https://github.com/swiftlang/swift"))
        let bareHost = ClipboardItem(text: "apple.com/mac", sourceBundleID: nil)
        #expect(bareHost.webURL == URL(string: "https://apple.com/mac"))
        let plain = ClipboardItem(text: "Hello world and welcome", sourceBundleID: nil)
        #expect(plain.webURL == nil)
        let image = ClipboardItem(imagePath: "/tmp/image.png", sourceBundleID: nil)
        #expect(image.webURL == nil)
    }
}
