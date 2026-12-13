import 'package:flutter/material.dart';

void main() {
  runApp(const LoadTestB2Load09App());
}

class LoadTestB2Load09App extends StatelessWidget {
  const LoadTestB2Load09App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load09',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const QuizPage(),
    );
  }
}

@immutable
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

const List<QuizQuestion> quizQuestions = [
  QuizQuestion(
    question: 'Which planet is known as the Red Planet?',
    options: ['Venus', 'Mars', 'Jupiter', 'Mercury'],
    correctIndex: 1,
  ),
  QuizQuestion(
    question: 'What is the largest animal on Earth?',
    options: ['African elephant', 'Blue whale', 'Giraffe', 'Saltwater crocodile'],
    correctIndex: 1,
  ),
  QuizQuestion(
    question: 'Which language has the most native speakers worldwide?',
    options: ['Spanish', 'Hindi', 'Mandarin Chinese', 'English'],
    correctIndex: 2,
  ),
];

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _current = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  void _answer(int index) {
    if (_selected != null) return;
    setState(() {
      _selected = index;
      if (index == quizQuestions[_current].correctIndex) _score++;
    });
  }

  void _next() {
    if (_selected == null) return;
    setState(() {
      if (_current + 1 < quizQuestions.length) {
        _current++;
        _selected = null;
      } else {
        _finished = true;
      }
    });
  }

  void _restart() {
    setState(() {
      _current = 0;
      _score = 0;
      _selected = null;
      _finished = false;
    });
  }

  Color _optionColor(bool correct) =>
      correct ? Colors.green.shade600 : Colors.red.shade400;

  IconData _optionIcon(bool correct) =>
      correct ? Icons.check_circle : Icons.cancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Results')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 72),
              const SizedBox(height: 16),
              Text(
                'You scored $_score of ${quizQuestions.length}!',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }
    final question = quizQuestions[_current];
    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_current + 1} of ${quizQuestions.length}'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(value: (_current + 1) / quizQuestions.length),
              const SizedBox(height: 24),
              Text(
                question.question,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              for (var i = 0; i < question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OptionTile(
                    label: question.options[i],
                    selected: _selected == i,
                    revealed: _selected != null,
                    correct: i == question.correctIndex,
                    color: _optionColor,
                    icon: _optionIcon,
                    onTap: () => _answer(i),
                  ),
                ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _selected == null ? null : _next,
                icon: Icon(
                  _current + 1 == quizQuestions.length
                      ? Icons.flag
                      : Icons.arrow_forward,
                ),
                label: Text(
                  _current + 1 == quizQuestions.length
                      ? 'See Results'
                      : 'Next Question',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final bool revealed;
  final bool correct;
  final Color Function(bool correct) color;
  final IconData Function(bool correct) icon;
  final VoidCallback onTap;

  const OptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.revealed,
    required this.correct,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showState = revealed && selected;
    return OutlinedButton(
      onPressed: revealed ? null : onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: showState ? color(correct) : scheme.onSurface,
        side: BorderSide(
          color: showState ? color(correct) : scheme.outlineVariant,
          width: showState ? 2 : 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (showState) Icon(icon(correct)),
        ],
      ),
    );
  }
}
