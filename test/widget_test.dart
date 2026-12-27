import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_listing_app/models/user.dart';
import 'package:user_listing_app/providers/user_provider.dart';
import 'package:user_listing_app/screens/user_list_screen.dart';
import 'package:user_listing_app/services/user_api_service.dart';

class _FakeUserApiService extends UserApiService {
  final List<User> users;
  final Exception? error;

  _FakeUserApiService({this.users = const [], this.error});

  @override
  Future<List<User>> fetchUsers() async {
    if (error != null) throw error!;
    return users;
  }
}

User _sampleUser(int id, String name, String email, String phone) {
  return User(
    id: id,
    name: name,
    username: name.toLowerCase().replaceAll(' ', '_'),
    email: email,
    phone: phone,
    website: 'example.com',
    address: const Address(
      street: 'Main St',
      suite: 'Apt 1',
      city: 'Metropolis',
      zipcode: '12345',
      geo: Geo(lat: '0.0', lng: '0.0'),
    ),
    company: const Company(
      name: 'Acme Corp',
      catchPhrase: 'Building things',
      bs: 'tech',
    ),
  );
}

void main() {
  testWidgets('displays users and filters by name', (tester) async {
    final provider = UserProvider(
      apiService: _FakeUserApiService(
        users: [
          _sampleUser(1, 'Leanne Graham', 'leanne@example.com', '1-770-736-8031'),
          _sampleUser(2, 'Ervin Howell', 'ervin@example.com', '010-692-6593'),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: UserListScreen(provider: provider)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Ervin Howell'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Leanne');
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Ervin Howell'), findsNothing);
  });

  testWidgets('displays error state and retries', (tester) async {
    final provider = UserProvider(
      apiService: _FakeUserApiService(
        error: const ApiException('Network error'),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: UserListScreen(provider: provider)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Network error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
