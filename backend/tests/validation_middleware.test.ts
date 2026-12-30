import { validate, ratingValidation } from '../src/middleware/validation.middleware';

const run = async (body: Record<string, unknown>) => {
    const next = jest.fn();
    await validate(ratingValidation)({ body } as any, {} as any, next);
    return next;
};

const valid = { musicItemId: '123e4567-e89b-42d3-a456-426614174000', rating: 5 };

describe('validation middleware', () => {
    it('calls next for a valid rating', async () => {
        const next = await run(valid);
        expect(next).toHaveBeenCalledTimes(1);
        expect(next).toHaveBeenCalledWith();
    });

    it.each([
        [{ ...valid, musicItemId: 'x' }, 'Valid music item ID is required'],
        [{ ...valid, rating: 11 }, 'Rating must be between 1 and 10'],
        [{ ...valid, tags: 'pop' }, 'Tags must be an array'],
        [{ ...valid, tags: [1] }, 'Each tag must be a string'],
    ])('rejects %j', async (body, message) => {
        const next = await run(body);
        expect(next).toHaveBeenCalledTimes(1);
        expect(next).toHaveBeenCalledWith(expect.objectContaining({
            statusCode: 400,
            message: `Validation failed: ${message}`
        }));
    });
});
