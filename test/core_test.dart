import 'package:flutter_test/flutter_test.dart';
import 'package:taleb_base/core/html_text.dart';
import 'package:taleb_base/data/models.dart';

void main() {
  group('html_text', () {
    test('plainText strips tags and keeps breaks', () {
      expect(plainText('أ<b>ب</b><br>ج'), 'أب\nج');
    });
    test('richSegments marks bold', () {
      final segs = richSegments('قبل <b>غامق</b> بعد');
      expect(segs.map((s) => s.text).join(), 'قبل غامق بعد');
      expect(segs[1].bold, isTrue);
    });
    test('entities decoded', () {
      expect(plainText('a &amp; b'), 'a & b');
    });
  });

  group('models', () {
    test('question styles and correct index', () {
      final q = Question.fromJson({
        'id': 1,
        't': 'س؟',
        's': 'CHOOSE_INCORRECT',
        'a': [
          {'t': 'أ', 'c': false},
          {'t': 'ب', 'c': true},
        ],
      });
      expect(q.style, QuestionStyle.chooseIncorrect);
      expect(q.isChoice, isTrue);
      expect(q.correctIndex, 1);
    });
    test('reveal is not choice', () {
      final q = Question.fromJson({
        'id': 2,
        't': 'عرّف',
        's': 'REVEAL',
        'a': [
          {'t': 'إظهار الإجابة', 'c': true},
        ],
      });
      expect(q.isChoice, isFalse);
    });
    test('category tree parses counts', () {
      final c = CategoryNode.fromJson({
        'id': 1,
        'name': 'مادة',
        'q': 10,
        'eq': 4,
        'children': [
          {'id': 2, 'name': 'درس', 'q': 10, 'children': []},
        ],
      });
      expect(c.questionsCount, 10);
      expect(c.children.single.isLeaf, isTrue);
    });
  });
}
