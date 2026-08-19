import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => LevelProvider()),
        ChangeNotifierProvider(create: (_) => HintProvider()),
      ],
      child: const EmojiGuessGame(),
    ),
  );
}

class EmojiGuessGame extends StatelessWidget {
  const EmojiGuessGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emoji Guess Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const Splash(),
        '/levelSelect': (context) => const LevelSelect(),
        '/game': (context) => const Game(),
        '/results': (context) => const Results(),
      },
    );
  }
}

// Level class
class Level {
  final int id;
  final String title;
  final List<EmojiPuzzle> puzzles;

  Level({required this.id, required this.title, required this.puzzles});
}

// EmojiPuzzle class
class EmojiPuzzle {
  final String emoji;
  final String answer;
  final List<String> letters;

  EmojiPuzzle({
    required this.emoji,
    required this.answer,
    required this.letters,
  });
}

// Player class
class Player {
  String name;
  int score;
  int hintsUsed;

  Player({this.name = 'Player', this.score = 0, this.hintsUsed = 0});
}

// GameProvider class
class GameProvider extends ChangeNotifier {
  final Player player = Player();
  final List<Level> levels = [];
  Level? currentLevel;
  EmojiPuzzle? currentPuzzle;
  List<String> selectedLetters = [];
  List<String?> filledSlots = [];
  int currentPuzzleIndex = 0;
  bool isComplete = false;

  GameProvider() {
    _initLevels();
  }

  void _initLevels() {
    levels.add(Level(
      id: 1,
      title: 'Easy',
      puzzles: [
        EmojiPuzzle(emoji: '😀', answer: 'SMILE', letters: ['S', 'M', 'I', 'L', 'E', 'A', 'B']),
        EmojiPuzzle(emoji: '🐶', answer: 'DOG', letters: ['D', 'O', 'G', 'C', 'T', 'R']),
        EmojiPuzzle(emoji: '🍎', answer: 'APPLE', letters: ['A', 'P', 'L', 'E', 'Z', 'K']),
      ],
    ));

    levels.add(Level(
      id: 2,
      title: 'Medium',
      puzzles: [
        EmojiPuzzle(emoji: '🎉', answer: 'PARTY', letters: ['P', 'A', 'R', 'T', 'Y', 'X', 'Q']),
        EmojiPuzzle(emoji: '⚽', answer: 'BALL', letters: ['B', 'A', 'L', 'L', 'M', 'N']),
        EmojiPuzzle(emoji: '🌧️', answer: 'RAIN', letters: ['R', 'A', 'I', 'N', 'W', 'P']),
      ],
    ));

    levels.add(Level(
      id: 3,
      title: 'Hard',
      puzzles: [
        EmojiPuzzle(emoji: '🎯', answer: 'TARGET', letters: ['T', 'A', 'R', 'G', 'E', 'T', 'Z']),
        EmojiPuzzle(emoji: '🚀', answer: 'ROCKET', letters: ['R', 'O', 'C', 'K', 'E', 'T', 'B']),
        EmojiPuzzle(emoji: '🎸', answer: 'GUITAR', letters: ['G', 'U', 'I', 'T', 'A', 'R', 'Y']),
      ],
    ));

    levels.add(Level(
      id: 4,
      title: 'Expert',
      puzzles: [
        EmojiPuzzle(emoji: '🦄', answer: 'UNICORN', letters: ['U', 'N', 'I', 'C', 'O', 'R', 'N', 'Z']),
        EmojiPuzzle(emoji: '🦖', answer: 'DINOSAUR', letters: ['D', 'I', 'N', 'O', 'S', 'A', 'U', 'R']),
        EmojiPuzzle(emoji: '🎭', answer: 'THEATER', letters: ['T', 'H', 'E', 'A', 'T', 'E', 'R', 'Z']),
      ],
    ));

    levels.add(Level(
      id: 5,
      title: 'Master',
      puzzles: [
        EmojiPuzzle(emoji: '🌈', answer: 'RAINBOW', letters: ['R', 'A', 'I', 'N', 'B', 'O', 'W', 'Z']),
        EmojiPuzzle(emoji: '🎹', answer: 'PIANO', letters: ['P', 'I', 'A', 'N', 'O', 'Z', 'X']),
        EmojiPuzzle(emoji: '🧩', answer: 'PUZZLE', letters: ['P', 'U', 'Z', 'Z', 'L', 'E', 'K']),
      ],
    ));
  }

  void selectLevel(Level level) {
    currentLevel = level;
    currentPuzzleIndex = 0;
    _loadPuzzle();
    notifyListeners();
  }

  void _loadPuzzle() {
    if (currentLevel != null && currentPuzzleIndex < currentLevel!.puzzles.length) {
      currentPuzzle = currentLevel!.puzzles[currentPuzzleIndex];
      filledSlots = List<String?>.filled(currentPuzzle!.answer.length, null);
      selectedLetters = List<String>.from(currentPuzzle!.letters);
      selectedLetters.shuffle(Random());
      isComplete = false;
    }
  }

  void selectLetter(String letter) {
    final emptyIndex = filledSlots.indexWhere((slot) => slot == null);
    if (emptyIndex != -1) {
      filledSlots[emptyIndex] = letter;
      notifyListeners();
      _checkCompletion();
    }
  }

  void removeLetter(int slotIndex) {
    if (slotIndex < filledSlots.length && filledSlots[slotIndex] != null) {
      filledSlots[slotIndex] = null;
      notifyListeners();
    }
  }

  void _checkCompletion() {
    final filled = filledSlots.where((slot) => slot != null).toList();
    if (filled.length == currentPuzzle!.answer.length) {
      final guessed = filledSlots.join('');
      if (guessed == currentPuzzle!.answer) {
        player.score += 10 * currentLevel!.id;
        isComplete = true;
        notifyListeners();
      }
    }
  }

  void nextPuzzle() {
    if (currentPuzzleIndex < currentLevel!.puzzles.length - 1) {
      currentPuzzleIndex++;
      _loadPuzzle();
    } else {
      isComplete = true;
    }
    notifyListeners();
  }

  bool get isLevelComplete {
    return currentPuzzleIndex >= currentLevel!.puzzles.length - 1 && isComplete;
  }

  void reset() {
    player.score = 0;
    player.hintsUsed = 0;
    currentPuzzleIndex = 0;
    _loadPuzzle();
    notifyListeners();
  }
}

// LevelProvider class
class LevelProvider extends ChangeNotifier {
  final List<Level> levels = [];

  LevelProvider() {
    levels.addAll([
      Level(id: 1, title: 'Easy', puzzles: []),
      Level(id: 2, title: 'Medium', puzzles: []),
      Level(id: 3, title: 'Hard', puzzles: []),
      Level(id: 4, title: 'Expert', puzzles: []),
      Level(id: 5, title: 'Master', puzzles: []),
    ]);
  }

  List<Level> getLevels() {
    return levels;
  }
}

// HintProvider class
class HintProvider extends ChangeNotifier {
  final Map<int, int> hintsUsedPerPuzzle = {};

  int getHintsForPuzzle(int puzzleIndex) {
    return hintsUsedPerPuzzle[puzzleIndex] ?? 0;
  }

  void useHint(int puzzleIndex, GameProvider gameProvider) {
    final puzzle = gameProvider.currentPuzzle;
    if (puzzle == null) return;

    final answer = puzzle.answer;
    final filledSlots = gameProvider.filledSlots;

    // Find first empty slot
    final emptyIndex = filledSlots.indexWhere((slot) => slot == null);
    if (emptyIndex != -1) {
      filledSlots[emptyIndex] = answer[emptyIndex];
      gameProvider.player.hintsUsed++;
      hintsUsedPerPuzzle[puzzleIndex] = getHintsForPuzzle(puzzleIndex) + 1;
      gameProvider.notifyListeners();
      gameProvider._checkCompletion();
    }
  }

  void useUnlimitedHint(int puzzleIndex, GameProvider gameProvider) {
    final puzzle = gameProvider.currentPuzzle;
    if (puzzle == null) return;

    final answer = puzzle.answer;
    final filledSlots = gameProvider.filledSlots;

    for (int i = 0; i < filledSlots.length; i++) {
      if (filledSlots[i] == null) {
        filledSlots[i] = answer[i];
        gameProvider.player.hintsUsed++;
      }
    }
    hintsUsedPerPuzzle[puzzleIndex] = getHintsForPuzzle(puzzleIndex) + 1;
    gameProvider.notifyListeners();
    gameProvider._checkCompletion();
  }

  void reset() {
    hintsUsedPerPuzzle.clear();
    notifyListeners();
  }
}

// Splash Screen
class Splash extends StatefulWidget {
  const Splash({Key? key}) : super(key: key);

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, '/levelSelect');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_emotions, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              'Emoji Guess Game',
              style: TextStyle(
                fontSize: 32,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// Level Select Screen
class LevelSelect extends StatelessWidget {
  const LevelSelect({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final levelProvider = Provider.of<LevelProvider>(context);
    final levels = levelProvider.getLevels();

    return Scaffold(
      appBar: AppBar(title: const Text('Select Level')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.5,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final level = levels[index];
            return GestureDetector(
              onTap: () {
                Provider.of<GameProvider>(context, listen: false).selectLevel(level);
                Navigator.pushNamed(context, '/game');
              },
              child: Card(
                elevation: 5,
                child: Center(
                  child: Text(
                    level.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Game Screen
class Game extends StatelessWidget {
  const Game({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final hintProvider = Provider.of<HintProvider>(context);
    final puzzle = gameProvider.currentPuzzle;

    if (puzzle == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('No puzzle')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Level ${gameProvider.currentLevel?.title ?? ''}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text('Score: ${gameProvider.player.score}')),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            puzzle.emoji,
            style: const TextStyle(fontSize: 60),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(puzzle.answer.length, (index) {
              return Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    gameProvider.filledSlots[index] ?? '',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 30),
          Wrap(
            spacing: 12,
            children: puzzle.letters.map((letter) {
              return ChoiceChip(
                label: Text(letter),
                selected: false,
                onSelected: (_) => gameProvider.selectLetter(letter),
              );
            }).toList(),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  hintProvider.useHint(gameProvider.currentPuzzleIndex, gameProvider);
                },
                icon: const Icon(Icons.lightbulb),
                label: const Text('Hint'),
              ),
              const SizedBox(width: 20),
              ElevatedButton.icon(
                onPressed: () {
                  hintProvider.useUnlimitedHint(gameProvider.currentPuzzleIndex, gameProvider);
                },
                icon: const Icon(Icons.lightbulb_circle),
                label: const Text('Unlimited Hint'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (gameProvider.isComplete)
            ElevatedButton(
              onPressed: () {
                if (gameProvider.currentPuzzleIndex <
                    (gameProvider.currentLevel?.puzzles.length ?? 0) - 1) {
                  gameProvider.nextPuzzle();
                } else {
                  Navigator.pushNamed(context, '/results');
                }
              },
              child: Text(gameProvider.isLevelComplete ? 'Finish' : 'Next'),
            ),
        ],
      ),
    );
  }
}

// Results Screen
class Results extends StatelessWidget {
  const Results({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, size: 100, color: Colors.amber),
            const SizedBox(height: 20),
            Text(
              'Game Completed!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              'Score: ${gameProvider.player.score}',
              style: const TextStyle(fontSize: 24),
            ),
            Text(
              'Hints Used: ${gameProvider.player.hintsUsed}',
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                gameProvider.reset();
                Provider.of<HintProvider>(context, listen: false).reset();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/levelSelect',
                  (route) => false,
                );
              },
              child: const Text('Play Again'),
            ),
          ],
        ),
      ),
    );
  }
}