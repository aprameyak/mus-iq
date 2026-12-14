import Testing
@testable import MusicApp

@MainActor
struct RatingViewModelStateTests {
    @Test func initialState() {
        let model = RatingViewModel()
        #expect(model.rating == 0)
        #expect(model.hoverRating == 0)
        #expect(model.postText == "")
        #expect(model.isSubmitting == false)
        #expect(model.errorMessage == nil)
    }

    @Test func setRatingUpdatesRating() {
        let model = RatingViewModel()
        model.setRating(7)
        #expect(model.rating == 7)
    }

    @Test func setHoverRatingUpdatesHoverRating() {
        let model = RatingViewModel()
        model.setHoverRating(4)
        #expect(model.hoverRating == 4)
    }
}
