import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../models/winner_history.dart'; // Ensure you have this model

class WinnerHistoryPage extends StatefulWidget {
  const WinnerHistoryPage({Key? key}) : super(key: key);

  @override
  State<WinnerHistoryPage> createState() => _WinnerHistoryPageState();
}

class _WinnerHistoryPageState extends State<WinnerHistoryPage> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedMonth;
  int? _selectedYear;

  final List<int> _months = List.generate(12, (index) => index + 1);
  final List<int> _years = [];

  bool _isLoading = false;
  List<WinnerHistory> _winnerList = [];

  @override
  void initState() {
    super.initState();
    _generateYears();
  }

  void _generateYears() {
    final currentYear = DateTime.now().year;
    _years.addAll(List.generate(10, (index) => currentYear - 5 + index));
  }

  Future<void> _fetchWinnerHistory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _winnerList.clear();
    });

    try {
      final response = await ApiService.fetchWinnerHistory(
        month: _selectedMonth!,
        year: _selectedYear!,
      );

      final data = jsonDecode(response.body);
      final List<dynamic> historyJson = data['winner_history'] ?? [];

      setState(() {
        _winnerList = historyJson
            .map((json) => WinnerHistory.fromJson(json))
            .toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch winner history: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _monthName(int monthNumber) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return monthNames[monthNumber - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Winner History'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: const Color.fromARGB(255,255,255,255),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Month and Year',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              // Month Dropdown
              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Month',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.calendar_today,
                    size: 18,
                  ), // Smaller icon
                ),
                value: _selectedMonth,
                items: _months
                    .map(
                      (month) => DropdownMenuItem(
                        value: month,
                        child: Text(_monthName(month)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _selectedMonth = value),
                validator: (value) =>
                    value == null ? 'Please select a month' : null,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Year',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.date_range, size: 18), // Smaller icon
                ),
                value: _selectedYear,
                items: _years
                    .map(
                      (year) => DropdownMenuItem(
                        value: year,
                        child: Text(year.toString()),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _selectedYear = value),
                validator: (value) =>
                    value == null ? 'Please select a year' : null,
              ),
              const SizedBox(height: 15),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _fetchWinnerHistory,
                  icon: const Icon(Icons.search, size: 20),
                  label: _isLoading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Fetch Winner History',
                          style: TextStyle(fontSize: 16),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent, // Blue button
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Results
              if (_winnerList.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      '🏆 Winners 🏆',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                         
                     ),
                    ),
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _winnerList.length,
                      itemBuilder: (context, index) {
                        final winner = _winnerList[index];
                        return Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: winner.profileUrl != null
                                ? CircleAvatar(
                                    backgroundImage: NetworkImage(
                                      winner.profileUrl!,
                                    ),
                                  )
                                : CircleAvatar(
                                    backgroundColor: Colors.blueAccent,
                                    child: Text(
                                      winner.winnerUsername.isNotEmpty
                                          ? winner.winnerUsername[0]
                                                .toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                            title: Text(
                              winner.contestName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              '🏆 Winner: ${winner.winnerUsername}\n📅 Week: ${winner.weekNumber}',
                              style: const TextStyle(
                                height: 1.5,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                )
              else if (!_isLoading &&
                  _selectedMonth != null &&
                  _selectedYear != null)
                const Center(
                  child: Text(
                    'No winners found for the selected month and year.',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
