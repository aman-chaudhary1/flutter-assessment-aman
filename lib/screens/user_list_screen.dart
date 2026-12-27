import 'package:flutter/material.dart';

import '../models/user.dart';
import '../providers/user_provider.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/user_card.dart';
import 'user_detail_screen.dart';

class UserListScreen extends StatefulWidget {
  final UserProvider provider;

  const UserListScreen({super.key, required this.provider});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  @override
  void initState() {
    super.initState();
    widget.provider.fetchUsers();
  }

  void _openUserDetail(User user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserDetailScreen(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        centerTitle: false,
        actions: [
          ListenableBuilder(
            listenable: widget.provider,
            builder: (context, _) {
              return IconButton(
                tooltip: 'Refresh users',
                onPressed: widget.provider.isLoading
                    ? null
                    : widget.provider.fetchUsers,
                icon: const Icon(Icons.refresh_rounded),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.provider,
        builder: (context, _) {
          if (widget.provider.isLoading && widget.provider.users.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (widget.provider.errorMessage != null &&
              widget.provider.users.isEmpty) {
            return ErrorStateWidget(
              message: widget.provider.errorMessage!,
              onRetry: widget.provider.fetchUsers,
            );
          }

          final users = widget.provider.users;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: SearchBarWidget(
                      query: widget.provider.searchQuery,
                      onChanged: widget.provider.updateSearchQuery,
                      onClear: widget.provider.clearSearch,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: widget.provider.fetchUsers,
                  child: users.isEmpty
                      ? _EmptySearchState(
                          query: widget.provider.searchQuery,
                          onClear: widget.provider.clearSearch,
                        )
                      : _ResponsiveUserList(
                          users: users,
                          onUserTap: _openUserDetail,
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ResponsiveUserList extends StatelessWidget {
  final List<User> users;
  final ValueChanged<User> onUserTap;

  const _ResponsiveUserList({
    required this.users,
    required this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width < 650) {
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final user = users[index];
              return UserCard(
                user: user,
                onTap: () => onUserTap(user),
              );
            },
          );
        }

        final crossAxisCount = width >= 1050 ? 3 : 2;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 108,
              ),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return UserCard(
                  user: user,
                  onTap: () => onUserTap(user),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  final String query;
  final VoidCallback onClear;

  const _EmptySearchState({
    required this.query,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.5,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_search_rounded,
                    size: 56,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No users found for "$query"',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: onClear,
                    child: const Text('Clear search'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
