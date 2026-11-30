import 'package:flutter_test/flutter_test.dart';
import 'package:study_cards_app/models/study_card.dart';
import 'package:study_cards_app/themes/card_themes.dart';

void main() {
  test('10 preset card themes are defined with unique IDs', () {
    expect(CardThemes.presets.length, 10);
    final ids = CardThemes.presets.map((t) => t.id).toSet();
    expect(ids.length, 10);
  });

  test('StudyCard.parseJsonString parses array with HTML and Chinese keys', () {
    const sample = '''
    [
      {
        "title": "卡片一",
        "content": "<p>支持 <b>HTML</b> 渲染</p>",
        "category": "算法",
        "isImportant": true
      },
      {
        "标题": "卡片二",
        "内容": "纯文本换行\\n第二行",
        "分类": "英语",
        "归档": true
      }
    ]
    ''';

    final cards = StudyCard.parseJsonString(sample);
    expect(cards.length, 2);
    expect(cards[0].title, '卡片一');
    expect(cards[0].containsHtml, isTrue);
    expect(cards[0].isImportant, isTrue);
    expect(cards[0].isMastered, isFalse);

    expect(cards[1].title, '卡片二');
    expect(cards[1].category, '英语');
    expect(cards[1].containsHtml, isFalse);
    expect(cards[1].isMastered, isTrue);
  });
}
