import 'package:flutter/material.dart';
import 'opportunity_service.dart';

class OpportunitiesScreen extends StatefulWidget {
  final String userId;
  const OpportunitiesScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen> {
  late Future<List<Map<String, dynamic>>> _futureOpportunities;

  @override
  void initState() {
    super.initState();
    _futureOpportunities = OpportunityService.fetchNearbyOpportunities(
      widget.userId,
    );
  }

  bool _isAccepting = false;
  String? _acceptError;

  Future<void> _acceptOpportunity(String requestId) async {
    setState(() {
      _isAccepting = true;
      _acceptError = null;
    });
    try {
      // Call backend to accept the task
      final success = await OpportunityService.acceptTask(
        requestId,
        widget.userId,
      );
      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Task accepted!')));
        setState(() {
          _futureOpportunities = OpportunityService.fetchNearbyOpportunities(
            widget.userId,
          );
        });
      } else {
        setState(() => _acceptError = 'Failed to accept task.');
      }
    } catch (e) {
      setState(() => _acceptError = 'Error: $e');
    } finally {
      setState(() => _isAccepting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Opportunities')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureOpportunities,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No opportunities found.'));
          }
          final opportunities = snapshot.data!;
          return ListView.builder(
            itemCount: opportunities.length,
            itemBuilder: (context, index) {
              final opp = opportunities[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opp['description'] ?? 'No description',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('Urgency: ${opp['urgency']}'),
                      Text(
                        'Skills: ${(opp['required_skills'] as List).join(', ')}',
                      ),
                      Text('Distance: ${opp['distance']} km'),
                      Text('Score: ${opp['score']}'),
                      if (opp['explanation'] != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Why recommended: ${opp['explanation']}',
                          style: const TextStyle(color: Colors.blueGrey),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed:
                                _isAccepting
                                    ? null
                                    : () =>
                                        _acceptOpportunity(opp['request_id']),
                            child:
                                _isAccepting
                                    ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                    : const Text('Accept'),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed:
                                _isAccepting
                                    ? null
                                    : () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Task rejected.'),
                                        ),
                                      );
                                    },
                            child: const Text('Reject'),
                          ),
                        ],
                      ),
                      if (_acceptError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _acceptError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
