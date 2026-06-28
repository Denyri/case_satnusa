import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../widgets/states/shimmer_loading.dart';
import '../widgets/states/empty_state.dart';
import '../widgets/errors/network_error_state.dart';
import '../widgets/cards/user_card.dart';
import '../widgets/headers/user_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<UserProvider>(
          builder: (context, provider, child) {
            final users = provider.users;

            Widget content;
            if (provider.isLoading) {
              content = const ShimmerLoading(itemCount: 8);
            } else if (provider.errorMessage != null) {
              content = NetworkErrorState(
                message: provider.errorMessage!,
                onRetry: () {
                  context.read<UserProvider>().fetchUsers();
                },
              );
            } else if (users.isEmpty) {
              content = const EmptyState(
                title: "TIDAK ADA USER",
                message: "Server saat ini kosong.",
                icon: Icons.group_off,
              );
            } else {
              content = ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  return UserCard(user: users[index]);
                },
              );
            }

            return Column(
              children: [
                UserHeader(totalUsers: users.length),
                Expanded(child: content),
              ],
            );
          },
        ),
      ),
    );
  }
}

