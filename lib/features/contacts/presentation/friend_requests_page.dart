import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/features/contacts/providers/contacts_providers.dart';
import 'package:flutter_mcp_test/shared/widgets/avatar_widget.dart';

class FriendRequestsPage extends ConsumerStatefulWidget {
  const FriendRequestsPage({super.key});

  @override
  ConsumerState<FriendRequestsPage> createState() =>
      _FriendRequestsPageState();
}

class _FriendRequestsPageState extends ConsumerState<FriendRequestsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isAccepting = false;
  bool _isRejecting = false;
  bool _isWithdrawing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _acceptRequest(String friendshipId) async {
    setState(() => _isAccepting = true);
    try {
      await ref.read(friendServiceProvider).acceptRequest(friendshipId);
      ref.invalidate(receivedRequestsProvider);
      ref.invalidate(friendsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已同意')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('操作失败')),
        );
      }
    } finally {
      setState(() => _isAccepting = false);
    }
  }

  Future<void> _rejectRequest(String friendshipId) async {
    setState(() => _isRejecting = true);
    try {
      await ref.read(friendServiceProvider).rejectRequest(friendshipId);
      ref.invalidate(receivedRequestsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已拒绝')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('操作失败')),
        );
      }
    } finally {
      setState(() => _isRejecting = false);
    }
  }

  Future<void> _withdrawRequest(String friendshipId) async {
    setState(() => _isWithdrawing = true);
    try {
      await ref.read(friendServiceProvider).withdrawRequest(friendshipId);
      ref.invalidate(sentRequestsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已撤回')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('操作失败')),
        );
      }
    } finally {
      setState(() => _isWithdrawing = false);
    }
  }

  Widget _buildReceivedTab() {
    return ref.watch(receivedRequestsProvider).when(
          data: (requests) {
            if (requests.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mark_email_read,
                        size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('暂无申请'),
                  ],
                ),
              );
            }
            return ListView.builder(
              itemCount: requests.length,
              itemBuilder: (_, index) {
                final req = requests[index];
                return ListTile(
                  leading: AvatarWidget(
                    avatarUrl: req.friendProfile.avatarUrl,
                    nickname: req.friendProfile.nickname,
                  ),
                  title: Text(req.friendProfile.nickname),
                  subtitle: Text(req.friendProfile.email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilledButton(
                        onPressed: _isAccepting
                            ? null
                            : () => _acceptRequest(req.id),
                        child: const Text('同意'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _isRejecting
                            ? null
                            : () => _rejectRequest(req.id),
                        child: const Text('拒绝'),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Text('加载失败')),
        );
  }

  Widget _buildSentTab() {
    return ref.watch(sentRequestsProvider).when(
          data: (requests) {
            if (requests.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mark_email_unread,
                        size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('暂无发出的申请'),
                  ],
                ),
              );
            }
            return ListView.builder(
              itemCount: requests.length,
              itemBuilder: (_, index) {
                final req = requests[index];
                return ListTile(
                  leading: AvatarWidget(
                    avatarUrl: req.friendProfile.avatarUrl,
                    nickname: req.friendProfile.nickname,
                  ),
                  title: Text(req.friendProfile.nickname),
                  subtitle: Text(req.friendProfile.email),
                  trailing: OutlinedButton(
                    onPressed: _isWithdrawing
                        ? null
                        : () => _withdrawRequest(req.id),
                    child: const Text('撤回'),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Text('加载失败')),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('好友申请'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '收到的申请'),
            Tab(text: '发出的申请'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildReceivedTab(),
          _buildSentTab(),
        ],
      ),
    );
  }
}
