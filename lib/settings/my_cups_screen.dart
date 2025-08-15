import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyCupsScreen extends StatefulWidget {
  const MyCupsScreen({super.key});

  @override
  State<MyCupsScreen> createState() => _MyCupsScreenState();
}

class _MyCupsScreenState extends State<MyCupsScreen> {
  List<Cup> _cups = [];

  @override
  void initState() {
    super.initState();
    _loadCups();
  }

  Future<void> _loadCups() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? cupStrings = prefs.getStringList('cups');
    if (cupStrings != null) {
      setState(() {
        _cups = cupStrings.map((str) => Cup.fromJson(str)).toList();
      });
    } else {
      // Không load default cups - để trống
      setState(() {
        _cups = [];
      });
    }
  }

  Future<void> _saveCups() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> cupStrings = _cups.map((cup) => cup.toJson()).toList();
    await prefs.setStringList('cups', cupStrings);
  }

  void _addCup() {
    _showVolumeDialog(
      title: 'Add New Cup',
      onSave: (volume) {
        setState(() {
          _cups.add(Cup(name: '${volume} mL', volume: volume, iconIndex: 0));
        });
        _saveCups();
      },
    );
  }

  void _editCup(int index, Cup oldCup) {
    _showVolumeDialog(
      title: 'Edit Cup',
      initialVolume: oldCup.volume,
      onSave: (volume) {
        setState(() {
          _cups[index] = Cup(name: '${volume} mL', volume: volume, iconIndex: 0);
        });
        _saveCups();
      },
    );
  }

  void _deleteCup(int index) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text(
            'Delete Cup',
            style: TextStyle(color: Colors.black),
          ),
          content: const Text(
            'Are you sure to remove this transaction?',
            style: TextStyle(color: Colors.black),
          ),
          actions: <CupertinoDialogAction>[
            CupertinoDialogAction(
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.blue),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () {
                setState(() {
                  _cups.removeAt(index);
                });
                _saveCups();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showVolumeDialog({
    required String title,
    int initialVolume = 0,
    required Function(int) onSave,
  }) {
    final TextEditingController volumeController = TextEditingController(text: initialVolume.toString());
    
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            title,
            style: const TextStyle(color: Colors.black),
          ),
          content: Column(
            children: [
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: volumeController,
                placeholder: 'Volume (ml)',
                placeholderStyle: const TextStyle(color: Colors.grey),
                keyboardType: TextInputType.number,
                autofocus: true,
                style: const TextStyle(color: Colors.black),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
          actions: <CupertinoDialogAction>[
            CupertinoDialogAction(
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text(
                'OK',
                style: TextStyle(color: Colors.blue),
              ),
              onPressed: () {
                final volume = int.tryParse(volumeController.text.trim()) ?? 0;
                if (volume > 0) {
                  onSave(volume);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'My Cups',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add,
              color: Colors.blue,
            ),
            onPressed: _addCup,
          ),
        ],
      ),
      body: _cups.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_drink_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No cup yet',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Press + to add first cup',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _cups.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) {
                        newIndex -= 1;
                      }
                      final item = _cups.removeAt(oldIndex);
                      _cups.insert(newIndex, item);
                    });
                    _saveCups();
                  },
                  itemBuilder: (context, index) {
                    final cup = _cups[index];
                    return Container(
                      key: ValueKey(cup),
                      decoration: BoxDecoration(
                        border: index < _cups.length - 1 
                          ? Border(bottom: BorderSide(color: Colors.grey[200]!, width: 1))
                          : null,
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Reorder icon (6 dots)
                            Container(
                              width: 24,
                              height: 24,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 3,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[400],
                                          borderRadius: BorderRadius.circular(1.5),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Container(
                                        width: 3,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[400],
                                          borderRadius: BorderRadius.circular(1.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 3,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[400],
                                          borderRadius: BorderRadius.circular(1.5),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Container(
                                        width: 3,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[400],
                                          borderRadius: BorderRadius.circular(1.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 3,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[400],
                                          borderRadius: BorderRadius.circular(1.5),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Container(
                                        width: 3,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[400],
                                          borderRadius: BorderRadius.circular(1.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Cup icon
                            Image.asset(
                              'assets/cuplist/cup_${cup.iconIndex + 1}.png',
                              width: 24,
                              height: 24,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.local_drink_outlined,
                                  color: Colors.blue,
                                  size: 24,
                                );
                              },
                            ),
                            const SizedBox(width: 16),
                                                         // Volume text
                             Text(
                               '${cup.volume} mL',
                               style: const TextStyle(
                                 color: Colors.black,
                                 fontSize: 16,
                                 fontWeight: FontWeight.w500,
                               ),
                             ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.edit,
                                color: Colors.grey[600],
                                size: 20,
                              ),
                              onPressed: () => _editCup(index, cup),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () => _deleteCup(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}

// A helper class to save to SharedPreferences
class Cup {
  final String name;
  final int volume;
  final int iconIndex;

  Cup({required this.name, required this.volume, required this.iconIndex});

  factory Cup.fromJson(String json) {
    final parts = json.split('|');
    return Cup(
      name: parts[0], 
      volume: int.parse(parts[1]),
      iconIndex: parts.length > 2 ? int.parse(parts[2]) : 0,
    );
  }

  String toJson() => '$name|$volume|$iconIndex';
}
