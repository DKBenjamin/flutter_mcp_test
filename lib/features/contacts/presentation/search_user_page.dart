import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/core/utils/validators.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';
import 'package:flutter_mcp_test/shared/widgets/avatar_widget.dart';

class SearchUserPage extends ConsumerStatefulWidget {
  const SearchUserPage({super.key});

  @override
  ConsumerState<SearchUserPage> createState() => _SearchUserPageState();
}

class _SearchUserPageState extends ConsumerState<SearchUserPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  List<UserProfile> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _error;
  final Map<String, bool> _requestedUsers = {};

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _hasSearched = false;
      _results = [];
    });

    final email = _emailController.text.trim();
    try {
      final results =
          await ref.read(searchUserProvider(email).future);
      setState(() {
        _results = results;
        _hasSearched = true;
      });
    } catch (e) {
      setState(() {
        _error = '搜索失败，请稍后重试';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sendRequest(UserProfile user) async {
    try {
      await ref.read(friendServiceProvider).sendFriendRequest(user.id);
      setState(() {
        _requestedUsers[user.id] = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('好友申请已发送')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('发送申请失败，请稍后重试')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('搜索用户'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: '邮箱',
                        hintText: '输入对方邮箱地址',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: Validators.email,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _isLoading
                      ? const SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(),
                        )
                      : FilledButton(
                          onPressed: _search,
                          child: const Text('搜索'),
                        ),
                ],
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: _hasSearched && _results.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_search,
                            size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('未找到该用户'),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (_, index) {
                      final user = _results[index];
                      final isRequested = _requestedUsers[user.id] == true;
                      final isCurrentUser =
                          user.id == ref.read(currentUserIdProvider);

                      return ListTile(
                        leading: AvatarWidget(
                          avatarUrl: user.avatarUrl,
                          nickname: user.nickname,
                        ),
                        title: Text(user.nickname),
                        subtitle: Text(user.email),
                        trailing: isCurrentUser
                            ? const Text('我',
                                style: TextStyle(color: Colors.grey))
                            : isRequested
                                ? const OutlinedButton(
                                    onPressed: null,
                                    child: Text('已发送申请'),
                                  )
                                : FilledButton(
                                    onPressed: () => _sendRequest(user),
                                    child: const Text('添加好友'),
                                  ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
