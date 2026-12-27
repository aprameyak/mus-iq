import Foundation
import Testing
@testable import MusicApp

private struct ProfileFailure: LocalizedError {
    var errorDescription: String? { "profile unavailable" }
}

private func makeUser() throws -> User {
    let json = """
    {"id":"1","email":"ada@example.com","username":"ada","email_verified":true,"mfa_enabled":false,
     "role":"user","created_at":"2026-01-01T00:00:00.000Z","updated_at":"2026-01-01T00:00:00.000Z"}
    """
    return try JSONDecoder().decode(User.self, from: Data(json.utf8))
}

@MainActor
private final class StubProfileService: ProfileService {
    var fails = false

    override func getProfile() async throws -> UserProfile {
        if fails { throw ProfileFailure() }
        return UserProfile(user: try makeUser(), tasteScore: 0, totalRatings: 0, influence: 0)
    }
}

@MainActor
private final class StubSocialService: SocialService {
    override func getFollowing() async throws -> [SocialUser] { [] }
    override func getFollowers() async throws -> [SocialUser] { [] }
}

@MainActor
private final class StubPostService: PostService {
    var fails = false

    override func getUserPosts(userId: String, page: Int, limit: Int) async throws -> (items: [Post], hasMore: Bool, nextPage: Int?) {
        if fails { throw ProfileFailure() }
        return (items: [], hasMore: false, nextPage: nil)
    }
}

@MainActor
struct ProfileViewModelTests {
    private func makeModel(profile: StubProfileService, posts: StubPostService) -> ProfileViewModel {
        ProfileViewModel(profileService: profile, postService: posts, socialService: StubSocialService())
    }

    @Test func startsEmpty() {
        let model = ProfileViewModel()
        #expect(model.user == nil)
        #expect(model.posts.isEmpty)
        #expect(model.isLoading == false)
        #expect(model.isLoadingPosts == false)
        #expect(model.errorMessage == nil)
    }

    @Test func loadsOwnProfile() async {
        let model = makeModel(profile: StubProfileService(), posts: StubPostService())
        await model.loadFullProfile()
        #expect(model.user?.username == "ada")
        #expect(model.isLoading == false)
        #expect(model.errorMessage == nil)
    }

    @Test func reportsProfileFailure() async {
        let profile = StubProfileService()
        profile.fails = true
        let model = makeModel(profile: profile, posts: StubPostService())
        await model.loadFullProfile()
        #expect(model.user == nil)
        #expect(model.errorMessage == "profile unavailable")
        #expect(model.isLoading == false)
    }

    @Test func keepsUserWhenPostsFail() async {
        let posts = StubPostService()
        posts.fails = true
        let model = makeModel(profile: StubProfileService(), posts: posts)
        await model.loadFullProfile()
        #expect(model.user?.username == "ada")
        #expect(model.errorMessage == "profile unavailable")
        #expect(model.isLoading == false)
    }
}
