import 'package:digitalminaret/features/prayer_alarm/presentation/method_suggestion_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mail goes to the feedback address with an English subject', () {
    final uri = buildSuggestionMailUri(
      method: '  Abdest almak  ',
      kind: SuggestionKind.habit,
      details: 'Su & sabun',
      name: 'Ayşe',
      platform: 'iOS',
      locale: 'tr',
    );
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'osmyildiz1@gmail.com');
    final q = Uri.splitQueryString(uri.query);
    expect(q['subject'], '[Digital Minaret] Wake method: Abdest almak');
    expect(q['body'], contains('Method: Abdest almak'));
    expect(q['body'], contains('Category: habit'));
    expect(q['body'], contains('Details: Su & sabun'));
    expect(q['body'], contains('Name: Ayşe'));
    expect(q['body'], contains('App: Digital Minaret · iOS · tr'));
  });

  test('empty optional fields are left out of the body', () {
    final uri = buildSuggestionMailUri(
      method: 'Lamba',
      kind: SuggestionKind.other,
    );
    final body = Uri.splitQueryString(uri.query)['body']!;
    expect(body, isNot(contains('Details:')));
    expect(body, isNot(contains('Name:')));
  });
}
