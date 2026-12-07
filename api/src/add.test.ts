import { describe, it, expect } from "vitest"
import { add } from "./add"

describe('add', () => {
    it("should add two numbers", () => {
        const a = 2
        const b = 3

        const result = add(a, b)

        expect(result).toBe(5)
    })
})