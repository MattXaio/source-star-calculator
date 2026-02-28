import 'package:flutter/material.dart';
import 'dart:math'; // 用於 max()

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '源初之星計算器',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        fontFamily: 'Microsoft YaHei',
      ),
      home: const SourceStarCalculatorPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SourceStarCalculatorPage extends StatefulWidget {
  const SourceStarCalculatorPage({super.key});

  @override
  State<SourceStarCalculatorPage> createState() =>
      _SourceStarCalculatorPageState();
}

class _SourceStarCalculatorPageState extends State<SourceStarCalculatorPage> {
  final Map<String, TextEditingController> controllers = {};

  // 計算結果狀態
  int s3RoleScore = 0;
  int s3EquipmentScore = 0;
  int s3SkillScore = 0;
  int s3PetScore = 0;
  int s3ItemScore = 0;
  int s3TotalScore = 0; // 總養成分數
  int s3EarnedStars = 0; // 本賽季獲得的源初之星
  int totalSourceStars = 0; // 加總（初始10 + 獲得）
  int s1s2StarTotal = 0; //S1 S2 加總
  int Test = 0;

  @override
  void initState() {
    super.initState();
    final keys = [
      'S1源初',
      'S2源初',
      'S3角色等級',
      '現有經驗',
      '升級經驗',
      'S3武器',
      'S3副武器',
      'S3頭部',
      'S3鞋子',
      'S3盔甲',
      '主幻',
      '副幻1',
      '副幻2',
      '副幻3',
      ...List.generate(7, (i) => '戰技$i'),
      ...List.generate(7, (i) => '祕法$i'),
      ...List.generate(7, (i) => '光$i'),
      ...List.generate(7, (i) => '暗$i'),
      ...List.generate(7, (i) => '風$i'),
      ...List.generate(7, (i) => '水$i'),
      ...List.generate(7, (i) => '火$i'),
    ];
    for (var key in keys) {
      controllers[key] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // 安全解析輸入文字 → 數字（處理常見玩家輸入）
  int parseLevel(String? input, {int defaultValue = 0}) {
    if (input == null || input.trim().isEmpty) return defaultValue;
    String text = input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[級lvLV+\s/]'), '')
        .replaceAll(',', '')
        .replaceAllMapped(RegExp(r'(\d+)/\d+'), (m) => m.group(1)!);

    if (text == '滿' || text.contains('max') || text.contains('m'))
      return 250; // 假設上限250，可改
    if (text == '無' || text == '-' || text == '0') return 0;

    return int.tryParse(text) ?? double.tryParse(text)?.toInt() ?? defaultValue;
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blueAccent,
        ),
      ),
    );
  }

  Widget _buildInputRow(String label, String key) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(fontSize: 15)),
          ),
          Expanded(
            child: TextField(
              controller: controllers[key],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(vertical: 8),
                hintText: 'Value',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '計算結果',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12), //skillRelicExtra
          _buildResultRow('Test', '$Test 分'),
          _buildResultRow('S3角色評分', '$s3RoleScore 分'),
          _buildResultRow('S3裝備評分', '$s3EquipmentScore 分'),
          _buildResultRow('S3技能評分', '$s3SkillScore 分'),
          _buildResultRow('S3幻獸評分', '$s3PetScore 分'),
          _buildResultRow('S3古遺物評分', '$s3ItemScore 分'),
          _buildResultRow('S3總評分', '$s3TotalScore 分'),
          _buildResultRow('S3獲得源初之星', '$s3EarnedStars 顆'),
          const Divider(),
          _buildResultRow('源初之星加總', '$totalSourceStars 顆', isBold: true),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('源初之星計算器'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('現有源初之星'),
            _buildInputRow('S1源初之星', 'S1源初'),
            _buildInputRow('S2源初之星', 'S2源初'),

            _buildSectionTitle('S3養成等級'),
            _buildInputRow('現有經驗值', '現有經驗'),
            _buildInputRow('升級經驗值', '升級經驗'),
            _buildInputRow('角色等級', 'S3角色等級'),
            _buildInputRow('武器強化等級', 'S3武器'),
            _buildInputRow('副武器強化等級', 'S3副武器'),
            _buildInputRow('頭部強化等級', 'S3頭部'),
            _buildInputRow('盔甲強化等級', 'S3盔甲'),
            _buildInputRow('鞋子強化等級', 'S3鞋子'),

            _buildSectionTitle('幻獸等級'),
            _buildInputRow('主幻獸等級', '主幻'),
            _buildInputRow('副幻獸等級', '副幻1'),
            _buildInputRow('副幻獸等級', '副幻2'),
            _buildInputRow('副幻獸等級', '副幻3'),

            // 技能部分
            _buildSectionTitle('技能等級'),
            for (var skillElement in ['戰技', '祕法'])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputRow('$skillElement等級', '${skillElement}0'),
                  _buildInputRow('$skillElement等級', '${skillElement}1'),
                  _buildInputRow('$skillElement等級', '${skillElement}2'),
                  _buildInputRow('$skillElement等級', '${skillElement}3'),
                ],
              ),

            for (var element in ['光', '暗', '風', '水', '火'])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('$element 遺物強化等級'),
                  _buildInputRow('遺物強化等級', '${element}0'),
                  _buildInputRow('遺物強化等級', '${element}1'),
                  _buildInputRow('遺物強化等級', '${element}2'),
                  _buildInputRow('遺物強化等級', '${element}3'),
                ],
              ),

            _buildResultSection(),

            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      // 讀取並解析所有輸入（超過基礎的部分才計分）
                      int s3Role = max(
                        0,
                        parseLevel(controllers['S3角色等級']?.text) - 160,
                      );
                      int nowEXP = max(
                        0,
                        parseLevel(controllers['現有經驗']?.text) - 160,
                      );
                      int levlUpEXP = max(
                        0,
                        parseLevel(controllers['升級經驗']?.text) - 160,
                      );
                      int s3SubWeapon = max(
                        0,
                        parseLevel(controllers['S3副武器']?.text) - 160,
                      );
                      int s3Weapon = max(
                        0,
                        parseLevel(controllers['S3武器']?.text) - 160,
                      );
                      int s3Helmet = max(
                        0,
                        parseLevel(controllers['S3頭部']?.text) - 160,
                      );
                      int s3Armor = max(
                        0,
                        parseLevel(controllers['S3盔甲']?.text) - 160,
                      );
                      int s3Shoes = max(
                        0,
                        parseLevel(controllers['S3鞋子']?.text) - 160,
                      );

                      int mainPet = max(
                        0,
                        parseLevel(controllers['主幻']?.text) - 160,
                      );
                      int subPet1 = max(
                        0,
                        parseLevel(controllers['副幻1']?.text) - 160,
                      );
                      int subPet2 = max(
                        0,
                        parseLevel(controllers['副幻2']?.text) - 160,
                      );
                      int subPet3 = max(
                        0,
                        parseLevel(controllers['副幻3']?.text) - 160,
                      );

                      // 遺物：超過16的部分
                      int itemRelicExtra = 0;
                      for (var itemEle in ['光', '暗', '風', '水', '火']) {
                        for (int i = 0; i < 4; i++) {
                          int itemLv = parseLevel(
                            controllers['$itemEle$i']?.text,
                          );
                          itemRelicExtra += max(0, itemLv - 16);
                        }
                      }

                      // 技能：超過16的部分
                      int skillRelicExtra = 0;
                      for (var skillEle in ['戰技', '祕法']) {
                        for (int i = 0; i < 4; i++) {
                          int skillLv = parseLevel(
                            controllers['$skillEle$i']?.text,
                          );
                          skillRelicExtra += max(0, skillLv - 160);
                        }
                      }

                      int s1Star = max(
                        0,
                        parseLevel(controllers['S1源初']?.text),
                      );
                      int s2Star = max(
                        0,
                        parseLevel(controllers['S2源初']?.text),
                      );

                      Test = itemRelicExtra;

                      s3RoleScore =
                          (s3Role * 100) + ((nowEXP ~/ levlUpEXP) * 100); // 角色
                      s3EquipmentScore =
                          ((s3SubWeapon +
                              s3Weapon +
                              s3Helmet +
                              s3Armor +
                              s3Shoes) *
                          14); // 裝備類
                      s3SkillScore = skillRelicExtra * 5; //技能
                      s3PetScore =
                          ((mainPet + subPet1 + subPet2 + subPet3) * 6); // 幻獸
                      s3ItemScore = (itemRelicExtra * 26); // 遺物
                      // 計算總分
                      s3TotalScore =
                          s3RoleScore +
                          s3EquipmentScore +
                          s3SkillScore +
                          s3PetScore +
                          s3ItemScore;
                      //(s3Role * 100) +
                      //((nowEXP ~/ levlUpEXP) * 100) + // 角色
                      //((s3SubWeapon +
                      //        s3Weapon +
                      //        s3Helmet +
                      //        s3Armor +
                      //        s3Shoes) *
                      //    14) + // 裝備類
                      //((mainPet + subPet1 + subPet2 + subPet3) * 6) + // 幻獸
                      //(itemRelicExtra * 57); // 遺物

                      //S1+S2
                      s1s2StarTotal = s1Star + s2Star;
                      // 源初之星
                      s3EarnedStars = s3TotalScore ~/ 13 + 65;
                      totalSourceStars = s1s2StarTotal + s3EarnedStars;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('計算完成！源初之星加總：$totalSourceStars 顆'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 60,
                      vertical: 16,
                    ),
                    backgroundColor: Colors.blueAccent,
                  ),
                  child: const Text(
                    '計算',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
