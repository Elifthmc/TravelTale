import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  static const int gridSize = 20;
  List<int> snake = [45, 65, 85];
  int food = 250;
  String direction = 'down';
  Timer? timer;
  bool isPlaying = false;
  int score = 0;

  void startGame() {
    setState(() {
      isPlaying = true;
      snake = [45, 65, 85];
      direction = 'down';
      score = 0;
    });
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      updateSnake();
    });
  }

  void updateSnake() {
    setState(() {
      int head = snake.last;
      int nextHead;

      switch (direction) {
        case 'up':
          nextHead = head < gridSize ? head + gridSize * (gridSize - 1) : head - gridSize;
          break;
        case 'down':
          nextHead = head >= gridSize * (gridSize - 1) ? head - gridSize * (gridSize - 1) : head + gridSize;
          break;
        case 'left':
          nextHead = head % gridSize == 0 ? head + gridSize - 1 : head - 1;
          break;
        case 'right':
          nextHead = (head + 1) % gridSize == 0 ? head - gridSize + 1 : head + 1;
          break;
        default:
          nextHead = head;
      }

      if (snake.contains(nextHead)) {
        gameOver();
      } else {
        snake.add(nextHead);
        if (nextHead == food) {
          score++;
          food = Random().nextInt(gridSize * gridSize);
          while (snake.contains(food)) {
            food = Random().nextInt(gridSize * gridSize);
          }
        } else {
          snake.removeAt(0);
        }
      }
    });
  }

  void gameOver() {
    timer?.cancel();
    isPlaying = false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Oyun Bitti!'),
        content: Text('Skorunuz: $score'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              startGame();
            },
            child: const Text('Tekrar Oyna'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (details) {
          if (details.delta.dy > 0 && direction != 'up') {
            direction = 'down';
          } else if (details.delta.dy < 0 && direction != 'down') {
            direction = 'up';
          }
        },
        onHorizontalDragUpdate: (details) {
          if (details.delta.dx > 0 && direction != 'left') {
            direction = 'right';
          } else if (details.delta.dx < 0 && direction != 'right') {
            direction = 'left';
          }
        },
        child: Column(
          children: [
            const SizedBox(height: 50),
            Text(
              'Skor: $score',
              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: gridSize * gridSize,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridSize,
                    ),
                    itemBuilder: (context, index) {
                      if (snake.contains(index)) {
                        return Container(
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: snake.last == index ? Colors.green : Colors.green[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }
                      if (index == food) {
                        return Container(
                          margin: const EdgeInsets.all(1),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        );
                      }
                      return Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (!isPlaying)
              Padding(
                padding: const EdgeInsets.only(bottom: 50.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  onPressed: startGame,
                  child: const Text('OYUNU BAŞLAT', style: TextStyle(fontSize: 20)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
