
import Foundation
import FoundationModels

@Generable
struct GeneratedTopicDraft {
    @Guide(description: "Short topic title, under 6 words, summarizing what this question tests.")
    var title: String

    @Guide(description: "A clear, specific test question drawn directly from the source material. Should require genuine recall, not just recognition.")
    var question: String

    @Guide(description: "A short hint, under 12 words, that nudges recall without giving away the answer.")
    var quickHint: String

    @Guide(description: "The correct, complete model answer to the question, drawn directly from the source material. 1-3 sentences.")
    var modelAnswer: String

    @Guide(description: "Exactly one word: Easy, Medium, or Hard.")
    var difficulty: String
}

@Generable
struct GeneratedConceptDraft {
    @Guide(description: "A short, clear title for this overall subject/concept, under 5 words.")
    var conceptTitle: String

    @Guide(description: "Between 3 and 6 distinct test questions covering the most important, separate ideas in the source material. Avoid near-duplicate questions.")
    var topics: [GeneratedTopicDraft]
}


/// Generates a draft Concept + Topics from raw source material (pasted notes, or
/// OCR'd text from a photo) using the same on-device FoundationModels session
/// pattern as AIEvaluationEngine. Nothing is saved here — ImportConceptView shows
/// the draft for review/editing before it's ever committed to SwiftData.
actor ConceptGenerationEngine {
    static let shared = ConceptGenerationEngine()
    private init() {}

    enum GenerationError: LocalizedError {
        case emptySource
        case noTopicsGenerated

        var errorDescription: String? {
            switch self {
            case .emptySource:
                return "Add some notes first — there's nothing to generate questions from."
            case .noTopicsGenerated:
                return "Couldn't generate questions from that material. Try adding more detail."
            }
        }
    }

    func generate(sourceText: String) async throws -> GeneratedConceptDraft {
        let trimmed = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw GenerationError.emptySource }

        let instructions = """
        You are ClarityAI's content generator. Turn a student's raw notes into a
        focused set of active-recall test questions.

        RULES:
        - Generate between 3 and 6 questions, one per distinct idea in the notes.
        - Never invent facts that are not present in the source material.
        - Questions must require genuine recall, not just recognition — avoid
          true/false or fill-in-the-blank phrasing lifted verbatim from the text.
        - Each model answer must be fully supported by the source material.
        """

        let session = LanguageModelSession(instructions: instructions)

        let response = try await session.respond(generating: GeneratedConceptDraft.self) {
            Prompt("""
            Generate test questions from these notes:

            \(trimmed)
            """)
        }

        guard !response.content.topics.isEmpty else { throw GenerationError.noTopicsGenerated }
        return response.content
    }
}
