import Testing
@testable import MusicApp

@MainActor
struct RatingViewModelValidationTests {
    @Test func acceptsRatingsWithinBounds() {
        let model = RatingViewModel()
        model.setRating(1)
        #expect(model.rating == 1)
        model.setRating(10)
        #expect(model.rating == 10)
        #expect(model.errorMessage == nil)
    }

    @Test func rejectsRatingsOutsideBounds() {
        let model = RatingViewModel()
        model.setRating(6)
        model.setRating(0)
        #expect(model.rating == 6)
        #expect(model.errorMessage == "Rating must be between 1 and 10")
        model.setRating(11)
        #expect(model.rating == 6)
    }

    @Test func hoverRatingStaysWithinBounds() {
        let model = RatingViewModel()
        model.setHoverRating(8)
        #expect(model.hoverRating == 8)
        model.setHoverRating(12)
        #expect(model.hoverRating == 8)
    }

    @Test func submitWithoutRatingSetsError() async {
        let model = RatingViewModel()
        let submitted = await model.submitRating(for: "item-1")
        #expect(submitted == false)
        #expect(model.errorMessage == "Please select a rating")
        #expect(model.isSubmitting == false)
    }
}
