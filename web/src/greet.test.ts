import { describe, it, expect } from "vitest"
import { greet } from "./greet"

describe("greet", () => {
    it("should print a name with a greeting", () => {
        const name = "Joe"

        const greeting = greet(name)

        expect(greeting).toBe("Hello, Joe")
    })
})