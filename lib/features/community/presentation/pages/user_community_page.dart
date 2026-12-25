import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/community_provider.dart';
import 'community_feed_screen.dart';

class UserCommunityPage extends StatelessWidget {
  const UserCommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
      ],
      child: const CommunityFeedScreen(),
    );
  }
}
