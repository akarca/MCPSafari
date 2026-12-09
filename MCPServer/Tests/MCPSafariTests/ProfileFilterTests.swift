import Foundation
import Testing
@testable import MCPSafari

/// `--profile` pins a server to Safari profiles of its own, so several agents can
/// each have a browser that the others' servers never see.
struct ProfileFilterTests {

    @Test func theFlagPinsTheServer() throws {
        #expect(
            try parseCommand(arguments: ["--profile", "default"], environment: [:])
                == .serve(port: 8089, logLevel: .notice, profiles: ["default"])
        )
    }

    @Test func theFlagCanBeRepeatedOrCommaSeparated() throws {
        #expect(
            try parseCommand(arguments: ["--profile", "A-1, B-2", "--profile", "C-3"], environment: [:])
                == .serve(port: 8089, logLevel: .notice, profiles: ["A-1", "B-2", "C-3"])
        )
    }

    @Test func duplicatesAreDroppedWhateverTheirCase() throws {
        #expect(
            try parseCommand(arguments: ["--profile", "abc-1,ABC-1"], environment: [:])
                == .serve(port: 8089, logLevel: .notice, profiles: ["abc-1"])
        )
    }

    @Test func theEnvironmentFillsInWhatTheFlagLeavesOut() throws {
        let environment = ["MCP_SAFARI_PROFILE": "ENV-UUID"]
        #expect(
            try parseCommand(arguments: [], environment: environment)
                == .serve(port: 8089, logLevel: .notice, profiles: ["ENV-UUID"])
        )
        #expect(
            try parseCommand(arguments: ["--profile", "FLAG-UUID"], environment: environment)
                == .serve(port: 8089, logLevel: .notice, profiles: ["FLAG-UUID"])
        )
        #expect(
            try parseCommand(arguments: [], environment: ["MCP_SAFARI_PROFILE": ""])
                == .serve(port: 8089, logLevel: .notice)
        )
    }

    @Test func anIdNoProfileCouldPresentIsRefusedAtLaunch() {
        for arguments in [
            ["--profile"],
            ["--profile", ""],
            ["--profile", "a,,b"],
            ["--profile", "has space"],
            ["--profile", "ünicode"],
        ] {
            #expect(throws: CLIError.self) { try parseCommand(arguments: arguments, environment: [:]) }
        }
        #expect(throws: CLIError.self) {
            try parseCommand(arguments: [], environment: ["MCP_SAFARI_PROFILE": "not/an/id"])
        }
    }

    @Test func doctorDoesNotTakeTheFlag() {
        #expect(throws: CLIError.self) {
            try parseCommand(arguments: ["doctor", "--profile", "default"], environment: [:])
        }
    }
}
