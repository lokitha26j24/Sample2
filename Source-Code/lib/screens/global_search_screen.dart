import 'package:flutter/material.dart';

import '../data/default_services.dart';
import '../models/service_item.dart';
import '../widgets/responsive_container.dart';
import '../widgets/service_card.dart';
import 'service_details_screen.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key, this.services});

  final List<ServiceItem>? services;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final List<ServiceItem> _allServices;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _allServices = widget.services ?? DefaultServices.items;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ServiceItem> get _filteredServices {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _allServices;
    }

    return _allServices.where((ServiceItem service) {
      return service.title.toLowerCase().contains(normalized) ||
          service.category.toLowerCase().contains(normalized) ||
          service.description.toLowerCase().contains(normalized);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = _filteredServices;

    return Scaffold(
      appBar: AppBar(title: const Text('Search Services')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (String value) {
                    setState(() {
                      _query = value;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Search by service name or category',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                              });
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'No services match "$_query".',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final service = results[index];
                      return ServiceCard(
                        service: service,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ServiceDetailsScreen(service: service),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
