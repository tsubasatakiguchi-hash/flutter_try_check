import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_try/task_model.dart';
import 'package:flutter_try/home_page.dart';
import 'package:flutter_try/tasklist_page.dart';
import 'package:flutter_try/taskedit_page.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [ //異なるボトムナビゲーションバーを持つ画面同士を繋ぐ大枠の遷移ルート。バーがない画面へのルートも作る。
        StatefulShellRoute.indexedStack( //異なるボトムナビゲーションバーを持つ画面を担う。違う種類の画面が出たらこの行が増える。
          builder: (context, state, navigationShell) {
            return MainScreen(navigationShell: navigationShell); //以下の内部システム(navigationShell)をUI(MainScreen)と繋げる。navigationshellはデータの塊、複数の能力を持つ。
          },
          branches: [ //建物全体、ボトムナビゲーションバー、タブの数

            StatefulShellBranch( //建物の中の部屋、タブそのもの、保存機能がある
              routes: [ //家具から家具への動線、タブが有している画面への遷移ルート、具体的なデータではなく動き方
                GoRoute( //具体的な家具、タブが有している様々な画面(一覧画面、詳細画面など)
                  path: '/',
                  builder: (context, state) {
                    return const HomePage();
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/list',
                  builder: (context, state) {
                    return const TaskListPage();
                  },
                ),
              ],
            ),
            
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/create', 
                  builder: (context, state) => const TaskEditPage(editingTask: null),
                ),
              ],
            ),       
          ],
        ),
        GoRoute(
          path: '/edit',
          builder: (context, state) {
            final task = state.extra as TaskModel?;
            return TaskEditPage(editingTask: task);
          },
        ),
      ],
    );

    return MaterialApp.router(

      theme: ThemeData(

        useMaterial3: true,
        brightness: Brightness.dark,

        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: const Color.fromARGB(255, 255, 0, 0),
        ),

        textTheme: GoogleFonts.notoSerifJpTextTheme(
          ThemeData(brightness: Brightness.dark).textTheme,
        )
       
      ),

      title: 'flutter_try',//タブ名
      routerConfig: router, //ここの変数は23行で定められている、go_routerの機能全体。
    );
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell, //navigationshell内のGoRouteで他全てのdartファイルの画面データを持つから、bodyで呼ぶ出すだけで完成する。
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex, //結果(画面への反映)
        onTap: (int index) { //具体的な動作
          navigationShell.goBranch(index); //信号送信
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'ホーム',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'リスト',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box),
            label: '新規作成/編集',
          ),
        ],
      ),
    );  
  }
}