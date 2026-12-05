import 'package:flutter/material.dart';

import 'ListSanphamSP.dart';
import 'Trang2.dart';
import 'Trang4.dart';
import 'TrangHoSo.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cửa hàng',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TrangChu(),
    );
  }
}

class TrangChu extends StatefulWidget {
  const TrangChu({super.key});

  @override
  State<TrangChu> createState() => _TrangChuState();
}

class _TrangChuState extends State<TrangChu> {
  // Lưu mục menu đang được chọn (0 -> 3)
  int selectedIndex = 0;

  // Danh sách các màn hình hiển thị trong body
  // Số lượng PHẢI KHỚP với menuItems
  final List<Widget> pages = [
    ListSanphamSP(), // 0: Trang chủ (danh sách sản phẩm)
    Trang2(), // 1: Trang 2
    TrangHoSo(), // 2: Hồ sơ
    Trang4(), // 3: Trang 4
  ];

  // Danh sách tên menu (4 mục)
  final List<String> menuItems = ['Home', 'Trang 2', 'Hồ sơ', 'Trang 4'];

  // Định nghĩa Icon cho từng Menu (4 icon)
  final List<IconData> menuIcons = [
    Icons.home,
    Icons.looks_two,
    Icons.person_outline,
    Icons.looks_4,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack giữ nguyên trạng thái từng trang khi chuyển menu
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: List.generate(
          menuItems.length,
          (i) => NavigationDestination(
            icon: Icon(menuIcons[i]),
            label: menuItems[i],
          ),
        ),
      ),
    );
  }
}
