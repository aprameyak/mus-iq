import Testing
@testable import MusicApp

private struct SocialFailure: Error {}

private final class StubSocialService: SocialServicing {
    var friends: [Friend] = []
    var error: Error?

    func getFriends() async throws -> [Friend] {
        if let error {
            throw error
        }
        return friends
    }
}

@MainActor
struct SocialViewModelTests {
    @Test func loadFriendsPopulatesList() async {
        let stub = StubSocialService()
        stub.friends = [
            Friend(
                id: "1",
                name: "Ada",
                username: "ada",
                avatar: "",
                compatibility: 90,
                topGenre: "jazz",
                sharedArtists: 2,
                status: .accepted,
                profilePictureUrl: nil
            )
        ]
        let model = SocialViewModel(socialService: stub)
        await model.loadFriends()
        #expect(model.friends.count == 1)
        #expect(model.friends[0].username == "ada")
        #expect(model.isLoading == false)
        #expect(model.errorMessage == nil)
    }

    @Test func loadFriendsSetsErrorMessage() async {
        let stub = StubSocialService()
        stub.error = SocialFailure()
        let model = SocialViewModel(socialService: stub)
        await model.loadFriends()
        #expect(model.friends.isEmpty)
        #expect(model.errorMessage != nil)
        #expect(model.isLoading == false)
    }
}
