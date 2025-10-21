import 'package:flutter/material.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "YU-GI-OH! DATABASE",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                // sau này sẽ đi tới màn hình card list
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Chức năng Start Game sắp có!")),
                );
              },
              child: const Text("Start Game"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Đang mở Card Collection...")),
                );
              },
              child: const Text("Card Collection"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Thoát ứng dụng
                Navigator.of(context).pop();
              },
              child: const Text("Exit"),
            ),
          ],
        ),
      ),
    );
  }
}
