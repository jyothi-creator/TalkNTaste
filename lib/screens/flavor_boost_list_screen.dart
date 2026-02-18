import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'technique_detail_screen.dart';

class FlavorBoostListScreen extends StatelessWidget {
  const FlavorBoostListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final boostsRef = FirebaseFirestore.instance
        .collection('techniques')
        .where('category', isEqualTo: 'flavor_boost');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flavor Boosts'),
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: boostsRef.snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No flavor boosts available yet.',
                  style: TextStyle(color: Colors.black54),
                ),
              );
            }

            final docs = snap.data!.docs;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Intro
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text(
                    "Small techniques that quietly elevate flavor, aroma, and depth.",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                      height: 1.35,
                    ),
                  ),
                ),

                // List
                Expanded(
                  child: ListView.separated(
                    padding:
                        const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data();

                      final String title =
                          (data['displayName'] ??
                                  data['title'] ??
                                  'Flavor Boost')
                              .toString()
                              .trim();

                      final String description =
                          (data['description'] ?? '')
                              .toString()
                              .trim();

                      return InkWell(
                        borderRadius:
                            BorderRadius.circular(18),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TechniqueDetailScreen(
                                techniqueId: doc.id,
                                recipeTitle: 'Flavor Boost',
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding:
                              const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 12,
                                offset:
                                    const Offset(0, 6),
                                color: Colors.black
                                    .withOpacity(0.05),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              // Icon accent
                              Container(
                                padding:
                                    const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(
                                          0xFFFFF3E0)
                                      .withOpacity(0.8),
                                  borderRadius:
                                      BorderRadius
                                          .circular(12),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome,
                                  size: 20,
                                  color: Color(
                                      0xFFFFA000),
                                ),
                              ),

                              const SizedBox(width: 14),

                              // Text
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    Text(
                                      title,
                                      style: theme
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                        fontWeight:
                                            FontWeight
                                                .w700,
                                      ),
                                    ),
                                    if (description
                                        .isNotEmpty) ...[
                                      const SizedBox(
                                          height: 6),
                                      Text(
                                        description,
                                        maxLines: 2,
                                        overflow:
                                            TextOverflow
                                                .ellipsis,
                                        style: theme
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                          color: Colors
                                              .black87,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              const Icon(
                                Icons.chevron_right,
                                color: Colors.black38,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
