import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/board_scope.dart';
import 'board_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BIZBLAH'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/mypage'),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // 전체 게시판
          BoardScreen(scope: BoardScope.all),
          // 브랜드 게시판
          if (user != null)
            BoardScreen(scope: BoardScope.brand, brandId: user.brandId)
          else
            const Center(child: Text('브랜드 정보를 불러올 수 없습니다')),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.forum),
            label: '전체',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: '브랜드',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/post/create'),
        child: const Icon(Icons.edit),
      ),
    );
  }
}
