import SwiftUI

enum TypingWordPuzzle {
    static let words = [
        "sunrise", "coffee", "morning", "awake", "bright", "focus",
        "energy", "stretch", "daylight", "sunshine", "breakfast", "move"
    ]

    static func matches(typedAnswer: String, targetWord: String) -> Bool {
        typedAnswer
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .caseInsensitiveCompare(targetWord) == .orderedSame
    }
}

struct TypingWordPuzzleView: View {
    let onSolveCompleted: () -> Void

    @State private var targetWord = TypingWordPuzzle.words.randomElement() ?? "sunrise"
    @State private var typedAnswer = ""
    @State private var feedback = "Type the word exactly as shown."
    @State private var isSolved = false
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 4) {
                Text("Typing Puzzle")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("TYPE THE WORD")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(Theme.textMuted)
            }

            Text(targetWord)
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundColor(Theme.primaryOrange)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Theme.cardSubtle)
                )
                .accessibilityLabel("Word to type: \(targetWord)")

            TextField("Type the word", text: $typedAnswer)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .textContentType(.none)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isInputFocused)
                .onSubmit(checkAnswer)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Theme.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Theme.cardBorder, lineWidth: 1)
                        )
                )
                .foregroundColor(.white)
                .accessibilityLabel("Type the displayed word")

            Text(feedback)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isSolved ? Theme.neonGreen : Theme.textMuted)
                .multilineTextAlignment(.center)

            Button(action: checkAnswer) {
                Text(isSolved ? "Completed" : "Check Word")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Theme.primaryOrange)
                    )
            }
            .disabled(typedAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSolved)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .onAppear {
            isInputFocused = true
        }
    }

    private func checkAnswer() {
        guard !isSolved else { return }

        guard TypingWordPuzzle.matches(typedAnswer: typedAnswer, targetWord: targetWord) else {
            feedback = "Not quite. Try again."
            typedAnswer = ""
            Haptics.error()
            return
        }

        isSolved = true
        feedback = "Word accepted!"
        Haptics.success()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            onSolveCompleted()
        }
    }
}
