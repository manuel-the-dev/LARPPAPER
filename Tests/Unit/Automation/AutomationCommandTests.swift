import XCTest
@testable import WallpaperMachine

final class AutomationCommandTests: XCTestCase {
    private func command(_ link: String) -> AutomationCommand? {
        URL(string: link).flatMap(AutomationCommand.init(url:))
    }

    func testLinksNameTheCommandAndItsDetails() {
        XCTAssertEqual(command("larppaper://play"), .play)
        XCTAssertEqual(command("larppaper://pause"), .pause)
        XCTAssertEqual(command("LARPPAPER://TOGGLE"), .togglePlayback, "scheme and command ignore case")
        XCTAssertEqual(command("larppaper://next"), .next(display: nil))
        XCTAssertEqual(command("larppaper://next?display=primary"), .next(display: "primary"))
        XCTAssertEqual(command("larppaper://previous"), .previous(display: nil))
        XCTAssertEqual(command("larppaper://previous?display=identity%3A%7B%7D"), .previous(display: "identity:{}"))
        XCTAssertEqual(command("larppaper://apply?id=3632513108"), .apply(wallpaperID: "3632513108", display: nil))
        XCTAssertEqual(
            command("larppaper://apply?id=image-Sunset%20.png&display=identity%3A%7B%7D"),
            .apply(wallpaperID: "image-Sunset .png", display: "identity:{}"))
        XCTAssertEqual(command("larppaper://apply?id=3632513108&display=all"), .applyEverywhere(wallpaperID: "3632513108"))
        XCTAssertEqual(command("larppaper://apply?display=ALL&id=image-Sunset%20.png"),
                       .applyEverywhere(wallpaperID: "image-Sunset .png"), "the value ignores case like the command does")
        XCTAssertEqual(command("larppaper://open"), .open(page: nil))
        XCTAssertEqual(command("larppaper://open?page=Settings"), .open(page: .settings))
        XCTAssertEqual(command("larppaper://playlist?id=plan%20one&display=secondary"), .applyPlaylist(planID: "plan one", display: "secondary"))
        XCTAssertEqual(command("larppaper://playlist?id=p"), .applyPlaylist(planID: "p", display: nil))
        XCTAssertEqual(command("larppaper://preset?id=preset%20one"), .applyPreset(presetID: "preset one"))
        XCTAssertEqual(command("larppaper://layout?id=desk"), .applyDisplayLayout(layoutID: "desk"))
    }

    func testMuteLinksTakeNothingAndKeepTheirOwnMeaning() {
        XCTAssertEqual(command("larppaper://mute"), .mute)
        XCTAssertEqual(command("larppaper://unmute"), .unmute)
        XCTAssertEqual(command("larppaper://togglemute"), .toggleMute)
        XCTAssertEqual(command("LARPPAPER://ToggleMute"), .toggleMute, "scheme and command ignore case")
        XCTAssertNotEqual(command("larppaper://togglemute"), command("larppaper://toggle"),
                          "muting is not playing and pausing")
    }

    /// Muting is one global switch: a link that names a display, a volume or anything else must
    /// not be read as the nearest thing it resembles, such as muting one display or setting a level.
    func testMuteLinksRefuseWhatTheyDoNotTake() {
        for link in [
            "larppaper://mute?display=primary", "larppaper://mute?x=1", "larppaper://mute?volume=0",
            "larppaper://unmute?display=primary", "larppaper://unmute?id=1",
            "larppaper://togglemute?display=a", "larppaper://togglemute?now=1",
            "larppaper://togglemute/extra", "larppaper://toggle-mute",
            "larppaper://volume?level=0",
        ] {
            XCTAssertNil(command(link), link)
        }
    }

    func testRandomTakesAnOptionalDisplayAndPool() {
        XCTAssertEqual(command("larppaper://random"), .random(display: nil, pool: .all))
        XCTAssertEqual(command("larppaper://random?display=primary"), .random(display: "primary", pool: .all))
        XCTAssertEqual(command("larppaper://random?from=favorites"), .random(display: nil, pool: .favorites))
        XCTAssertEqual(command("larppaper://random?display=a&from=all"), .random(display: "a", pool: .all))
        XCTAssertEqual(command("larppaper://RANDOM?from=Favorites&display=identity%3A%7B%7D"),
                       .random(display: "identity:{}", pool: .favorites), "the command and the pool ignore case")
        XCTAssertEqual(command("larppaper://random?display=all"), .random(display: "all", pool: .all),
                       "all is not a display here; running it reports an unknown display")
        XCTAssertEqual(command("larppaper://random?collection=Nature"),
                       .random(display: nil, pool: .all, collection: "Nature"))
        XCTAssertEqual(command("larppaper://random?display=primary&from=favorites&collection=Calm%20Scenes"),
                       .random(display: "primary", pool: .favorites, collection: "Calm Scenes"))
    }

    /// A pick is made at random, so a link that names a wallpaper, an unknown pool or anything
    /// else must not be read as the nearest thing it resembles.
    func testRandomRefusesWhatItDoesNotTake() {
        for link in [
            "larppaper://random?from=weekly", "larppaper://random?from=all&from=favorites",
            "larppaper://random?id=1", "larppaper://random?from=", "larppaper://random?display=a&display=b",
            "larppaper://random?from=favorites&volume=1", "larppaper://random/extra",
            "larppaper://random?from=collection",
            "larppaper://random?collection=",
            "larppaper://random?collection=a&collection=b",
        ] {
            XCTAssertNil(command(link), link)
        }
    }

    func testAPoolOffersTheWallpapersThatCanPlayInLibraryOrder() {
        let library = ["d", "a", "c", "b"]
        XCTAssertEqual(AutomationCommand.RandomPool.all.candidates(library: library, favorites: ["a", "x"], held: []), library)
        XCTAssertEqual(AutomationCommand.RandomPool.favorites.candidates(library: library, favorites: ["a", "b", "x"], held: []),
                       ["a", "b"], "a favorite that left the library is not offered")
        XCTAssertEqual(AutomationCommand.RandomPool.favorites.candidates(library: library, favorites: [], held: []), [])
        XCTAssertEqual(
            AutomationCommand.RandomPool.all.candidates(library: library, favorites: [], held: ["c"], collectionIDs: ["a", "c", "b", "missing"]),
            ["a", "b"], "collection narrows candidates in library order and excludes held or missing wallpapers")
        XCTAssertEqual(
            AutomationCommand.RandomPool.favorites.candidates(library: library, favorites: ["b", "d"], held: [], collectionIDs: ["a", "b"]),
            ["b"])
        XCTAssertEqual(
            AutomationCommand.RandomPool.all.candidates(library: library, favorites: [], held: [], excluded: ["a", "d"]),
            ["c", "b"], "wallpapers excluded from rotation are skipped by Random Wallpaper")
        XCTAssertEqual(
            AutomationCommand.RandomPool.all.candidates(
                library: library, favorites: [], held: [], excluded: ["a"], collectionIDs: ["a", "b"]),
            ["b"])
    }

    /// A pick is the user's own choice and so releases a wallpaper the app is holding back after
    /// a crash: chance must not be able to reopen it.
    func testAHeldBackWallpaperIsNeverOffered() {
        let library = ["a", "b", "c"]
        XCTAssertEqual(AutomationCommand.RandomPool.all.candidates(library: library, favorites: [], held: ["b"]), ["a", "c"])
        XCTAssertEqual(AutomationCommand.RandomPool.favorites.candidates(library: library, favorites: ["b", "c"], held: ["b"]), ["c"])
    }

    /// `all` means every display only on an apply link; the other commands still take a display's
    /// own selector and report an unknown one when they run.
    func testAllIsNotADisplayForAnyOtherCommand() {
        XCTAssertEqual(command("larppaper://next?display=all"), .next(display: "all"))
        XCTAssertEqual(command("larppaper://previous?display=all"), .previous(display: "all"))
        XCTAssertEqual(command("larppaper://playlist?id=p&display=all"), .applyPlaylist(planID: "p", display: "all"))
        XCTAssertEqual(command("larppaper://apply?id=1&display=primary"), .apply(wallpaperID: "1", display: "primary"))
    }

    func testAnythingElseIsRefusedRatherThanGuessed() {
        for link in [
            "https://play", "larppaper://", "larppaper://delete?id=1", "larppaper://apply",
            "larppaper://apply?id=", "larppaper://apply?id=1&id=2", "larppaper://play?now=1",
            "larppaper://next?display=a&volume=1", "larppaper://open?page=elsewhere",
            "larppaper://play/extra",
            "larppaper://previous?id=a", "larppaper://previous?display=a&display=b",
            "larppaper://playlist", "larppaper://playlist?id=a&id=b",
            "larppaper://preset?id=", "larppaper://preset?id=p&display=primary",
            "larppaper://layout?id=", "larppaper://layout?id=a&id=b", "larppaper://layout?id=a&display=primary",
            "larppaper://apply?display=all", "larppaper://apply?id=1&display=all&x=1",
            "larppaper://apply?id=1&display=all&display=primary", "larppaper://apply?id=&display=all",
            // Removing a wallpaper from a display is the menu bar's own command: no link blanks a display.
            "larppaper://remove", "larppaper://remove?display=primary", "larppaper://removewallpaper",
            "larppaper://eject?display=primary", "larppaper://clear",
            // Security boundary: desktop icons (which restart Finder), desktop widgets, presentation
            // mode, volume and favorite toggles are App Intents / HotKeys only, never URL links.
            "larppaper://toggledesktopicons", "larppaper://desktopicons",
            "larppaper://hideicons", "larppaper://toggle-desktop-icons",
            "larppaper://toggledesktopwidgets", "larppaper://desktopwidgets",
            "larppaper://presentation", "larppaper://togglepresentation",
            "larppaper://togglepresentationmode",
            "larppaper://togglefavorite", "larppaper://favorite?id=1",
            "larppaper://setvolume?level=50", "larppaper://volume?value=0.5",
            // The wallpaper carousel covers a display: a keyboard shortcut or the menu bar opens it, no link.
            "larppaper://carousel", "larppaper://carousel?display=primary",
            "larppaper://showcarousel", "larppaper://open?page=carousel",
        ] {
            XCTAssertNil(command(link), link)
        }
    }
}
