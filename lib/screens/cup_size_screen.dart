import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class CupSizeScreen extends StatefulWidget {
  final int currentCupSize;
  final Function(int) onCupSizeChanged;

  const CupSizeScreen({
    super.key,
    required this.currentCupSize,
    required this.onCupSizeChanged,
  });

  @override
  State<CupSizeScreen> createState() => _CupSizeScreenState();
}

class _CupSizeScreenState extends State<CupSizeScreen> {
  late int selectedCupSize;

  @override
  void initState() {
    super.initState();
    selectedCupSize = widget.currentCupSize;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Switch Cup Size',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
             body: SafeArea(
         child: Padding(
           padding: const EdgeInsets.all(20.0),
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               const SizedBox(height: 10),
               
                               // Grid of cup sizes
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                                         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                       crossAxisCount: 3,
                       crossAxisSpacing: 16,
                       mainAxisSpacing: 16,
                       childAspectRatio: 1.8,
                     ),
                    itemCount: 11, // 10 cup sizes + 1 add new button
                    itemBuilder: (context, index) {
                      if (index == 10) {
                        // Add new button
                        return _buildAddNewButton();
                      } else {
                        // Cup size buttons
                        final cupSizes = [100, 125, 150, 200, 250, 300, 350, 400, 500, 600];
                        final cupSize = cupSizes[index];
                        return _buildCupSizeButton(cupSize);
                      }
                    },
                  ),
                ),
             ],
           ),
         ),
       ),
    );
  }

  Widget _buildCupSizeButton(int cupSize) {
    final isSelected = selectedCupSize == cupSize;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCupSize = cupSize;
        });
        widget.onCupSizeChanged(cupSize);
        Navigator.pop(context);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3B9CF7) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF3B9CF7) : Colors.grey[300]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
                 child: Center(
           child: Text(
             '$cupSize mL',
             style: TextStyle(
               color: isSelected ? Colors.white : Colors.black,
               fontSize: 18,
               fontWeight: FontWeight.w600,
             ),
           ),
         ),
      ),
    );
  }

  Widget _buildAddNewButton() {
    return GestureDetector(
      onTap: () {
        _showAddNewCupDialog();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[300]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
                     children: [
             Icon(
               Icons.add,
               color: Colors.grey[600],
               size: 28,
             ),
             const SizedBox(height: 6),
             Text(
               'Add new',
               style: TextStyle(
                 color: Colors.grey[600],
                 fontSize: 16,
                 fontWeight: FontWeight.w500,
               ),
             ),
           ],
        ),
      ),
    );
  }

  void _showAddNewCupDialog() {
    final TextEditingController controller = TextEditingController();
    
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text(
            'Cup Size',
            style: TextStyle(color: Colors.black),
          ),
          content: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: CupertinoTextField(
                      controller: controller,
                      placeholder: 'Enter cup size',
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
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B9CF7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'ml',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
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
                final newSize = int.tryParse(controller.text.trim());
                if (newSize != null && newSize > 0) {
                  setState(() {
                    selectedCupSize = newSize;
                  });
                  widget.onCupSizeChanged(newSize);
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Close cup size screen
                }
              },
            ),
          ],
        );
      },
    );
  }
}
