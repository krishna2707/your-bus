import 'package:flutter/material.dart';
import '../models/bus_data_models.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';

class ResultsScreen extends StatefulWidget {
  final String from;
  final String to;
  final String sourceStopId;
  final String destinationStopId;
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;

  const ResultsScreen({
    super.key,
    required this.from,
    required this.to,
    required this.sourceStopId,
    required this.destinationStopId,
    this.selectedDate,
    this.selectedTime,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  String _sortBy = 'Time (Earlier First)';

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Available Buses',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '${widget.from} → ${widget.to}',
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateSelector(),
          Expanded(
            child: widget.sourceStopId.isEmpty || widget.destinationStopId.isEmpty
                ? const Center(child: Text('Please select valid source and destination stops.'))
                : FutureBuilder<List<BusRoute>>(
                    future: firebaseService.searchRoutes(widget.sourceStopId, widget.destinationStopId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      var routes = snapshot.data ?? [];

                      if (routes.isEmpty) {
                        return const Center(child: Text('No buses found for this route.'));
                      }

                      // Apply sorting based on SEGMENT time
                      if (_sortBy == 'Time (Earlier First)') {
                        routes.sort((a, b) {
                          String timeA = _getSegmentDetails(a)['departureTime'];
                          String timeB = _getSegmentDetails(b)['departureTime'];
                          return timeA.compareTo(timeB);
                        });
                      } else if (_sortBy == 'Price (Low to High)') {
                        routes.sort((a, b) {
                          double priceA = double.tryParse(_getSegmentDetails(a)['price'].replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
                          double priceB = double.tryParse(_getSegmentDetails(b)['price'].replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
                          return priceA.compareTo(priceB);
                        });
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: routes.length,
                        itemBuilder: (context, index) {
                          return _buildBusCard(routes[index]);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Extract segment-specific details from a multi-stop route
  Map<String, dynamic> _getSegmentDetails(BusRoute route) {
    try {
      final sourceDetail = route.stopDetails.firstWhere((s) => s['stopId'] == widget.sourceStopId);
      final destDetail = route.stopDetails.firstWhere((s) => s['stopId'] == widget.destinationStopId);

      return {
        'departureTime': sourceDetail['time'] ?? '',
        'arrivalTime': destDetail['time'] ?? '',
        'price': (double.tryParse(destDetail['priceFromStart'].toString()) ?? 0) - 
                 (double.tryParse(sourceDetail['priceFromStart'].toString()) ?? 0),
      };
    } catch (e) {
      return {'departureTime': '--', 'arrivalTime': '--', 'price': 0.0};
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.backgroundDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sort By',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _buildSortOption('Time (Earlier First)', setModalState),
                  _buildSortOption('Price (Low to High)', setModalState),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('Apply Filters'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortOption(String title, StateSetter setModalState) {
    return RadioListTile<String>(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      value: title,
      groupValue: _sortBy,
      activeColor: AppTheme.primary,
      onChanged: (value) {
        setModalState(() {
          _sortBy = value!;
        });
        setState(() {
          _sortBy = value!;
        });
      },
    );
  }


  Widget _buildDateSelector() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withOpacity(0.3),
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 7,
        itemBuilder: (context, index) {
          bool isSelected = index == 0;
          return Container(
            width: 60,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppTheme.primary : Colors.white.withOpacity(0.1),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index],
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? Colors.white : Colors.grey[400],
                  ),
                ),
                Text(
                  '${24 + index}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBusCard(BusRoute route) {
    final segment = _getSegmentDetails(route);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    route.busName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    route.busType,
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
              Text(
                '₹${segment['price']}',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTimeInfo(segment['departureTime'], 'Departure'),
              Column(
                children: [
                  Text(
                    route.duration,
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                      Container(width: 60, height: 1, color: AppTheme.primary),
                      Container(width: 8, height: 8, decoration: BoxDecoration(border: Border.all(color: AppTheme.primary, width: 2), shape: BoxShape.circle)),
                    ],
                  ),
                ],
              ),
              _buildTimeInfo(segment['arrivalTime'], 'Arrival'),
            ],
          ),
          const SizedBox(height: 16),
          if (route.tags.isNotEmpty)
            Row(
              children: route.tags.map((tag) => _buildTag(tag)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeInfo(String time, String label) {
    return Column(
      crossAxisAlignment: label == 'Departure' ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          time,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _buildTag(String tag) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        tag,
        style: const TextStyle(fontSize: 10, color: AppTheme.primary, fontWeight: FontWeight.bold),
      ),
    );
  }
}
