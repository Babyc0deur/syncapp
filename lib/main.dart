// lib/main.dartimport 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'service.dart';
import 'sync_site.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mSupply Sync Details',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const SyncListScreen(),
    );
  }
}

class SyncListScreen extends StatefulWidget {
  const SyncListScreen({super.key});

  @override
  _SyncListScreenState createState() => _SyncListScreenState();
}

class _SyncListScreenState extends State<SyncListScreen> {
  final DataService _dataService = DataService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<List<dynamic>> _allSiteRows = [];
  List<List<dynamic>> _filteredSiteRows = [];
  final List<SyncSite> _displayedSites = [];

  bool _isLoading = true;
  bool _isFetchingMore = false;
  String? _error;

  static const int _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _searchController.addListener(_filterSites);
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !_isFetchingMore) {
        _loadMoreSites();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      _allSiteRows = await _dataService.loadRawSyncData();
      _filteredSiteRows = _allSiteRows;
      _loadMoreSites();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _filterSites() {
    final query = _searchController.text.toLowerCase();
    if (!mounted) return;
    setState(() {
      _filteredSiteRows = _allSiteRows.where((row) {
        return row[0].toString().toLowerCase().contains(query) ||
            row[1].toString().toLowerCase().contains(query) ||
            row[2].toString().toLowerCase().contains(query) ||
            row[10].toString().toLowerCase().contains(query); // Search by sync username
      }).toList();
      _displayedSites.clear();
      _loadMoreSites();
    });
  }

  void _loadMoreSites() {
    if (_isFetchingMore || !mounted) return;
    if (_displayedSites.length >= _filteredSiteRows.length) return;

    setState(() => _isFetchingMore = true);

    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      final currentLength = _displayedSites.length;
      final end = (currentLength + _pageSize > _filteredSiteRows.length)
          ? _filteredSiteRows.length
          : currentLength + _pageSize;

      final nextPageRows = _filteredSiteRows.sublist(currentLength, end);
      final newSites =
      nextPageRows.map((row) => SyncSite.fromCsvRow(row)).toList();

      setState(() {
        _displayedSites.addAll(newSites);
        _isFetchingMore = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails Synchronisation Sites')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Rechercher par nom, région, utilisateur...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
          child: Text('Erreur: $_error',
              style: const TextStyle(color: Colors.red)));
    }
    if (_displayedSites.isEmpty && !_isFetchingMore) {
      return const Center(child: Text('Aucun site trouvé.'));
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _displayedSites.length + (_isFetchingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _displayedSites.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return SyncSiteCard(site: _displayedSites[index]);
      },
    );
  }
}

// Converted to a StatefulWidget to manage password visibility state
class SyncSiteCard extends StatefulWidget {
  final SyncSite site;
  const SyncSiteCard({super.key, required this.site});

  @override
  State<SyncSiteCard> createState() => _SyncSiteCardState();
}

class _SyncSiteCardState extends State<SyncSiteCard> {
  // State variables to track if passwords should be visible
  bool _syncPasswordVisible = false;
  bool _dropboxPasswordVisible = false;
  bool _ownCloudPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Text(widget.site.facilityName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${widget.site.district}, ${widget.site.region}'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 16),
                _buildDetailRow('Type d\'installation:', widget.site.installType),
                const SizedBox(height: 10),

                // Sync Credentials
                _buildDetailRow('Utilisateur Sync:', widget.site.syncUsername),
                if (widget.site.syncPassword != null)
                  _buildPasswordRow('Mot de passe Sync:', widget.site.syncPassword!,
                      _syncPasswordVisible, () {
                        setState(() => _syncPasswordVisible = !_syncPasswordVisible);
                      }),
                const SizedBox(height: 10),

                // Dropbox Credentials
                if (widget.site.dropboxEmail != null)
                  _buildDetailRow('Email Dropbox:', widget.site.dropboxEmail!),
                if (widget.site.dropboxPassword != null)
                  _buildPasswordRow('Mot de passe Dropbox:', widget.site.dropboxPassword!,
                      _dropboxPasswordVisible, () {
                        setState(
                                () => _dropboxPasswordVisible = !_dropboxPasswordVisible);
                      }),
                const SizedBox(height: 10),

                // ownCloud Credentials
                if (widget.site.ownCloudEmail != null)
                  _buildDetailRow('Email/User ownCloud:', widget.site.ownCloudEmail!),
                if (widget.site.ownCloudPassword != null)
                  _buildPasswordRow('Mot de passe ownCloud:',
                      widget.site.ownCloudPassword!, _ownCloudPasswordVisible, () {
                        setState(() =>
                        _ownCloudPasswordVisible = !_ownCloudPasswordVisible);
                      }),
              ],
            ),
          )
        ],
      ),
    );
  }

  // A simple row for displaying non-sensitive text
  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
            const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
        const SizedBox(height: 2),
        Text(value),
      ],
    );
  }

  // A special row for passwords with a hide/show toggle button
  Widget _buildPasswordRow(
      String label, String value, bool isVisible, VoidCallback onPressed) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
            const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(
              // Show asterisks if not visible, otherwise show the password
              child: Text(isVisible ? value : '••••••••'),
            ),
            IconButton(
              icon: Icon(
                isVisible ? Icons.visibility_off : Icons.visibility,
                size: 20,
              ),
              onPressed: onPressed,
            ),
          ],
        ),
      ],
    );
  }
}
