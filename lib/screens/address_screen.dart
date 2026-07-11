import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/dummy_data.dart';
import '../models/address.dart';
import '../theme/app_colors.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black,
        title: Text('Shipping Address',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: savedAddresses.isEmpty
          ? _emptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedAddresses.length,
              itemBuilder: (context, index) {
                final addr = savedAddresses[index];
                return _addressCard(addr, index);
              },
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: () => _openAddressForm(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text('ADD NEW ADDRESS',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15)),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No address saved yet',
              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _addressCard(Address addr, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.home_outlined, size: 20),
              const SizedBox(width: 8),
              Text(addr.name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _openAddressForm(address: addr, index: index),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                onPressed: () {
                  setState(() => savedAddresses.removeAt(index));
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(addr.phone, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(addr.addressLine, style: GoogleFonts.poppins(fontSize: 14)),
          Text('${addr.city}, ${addr.state} - ${addr.pinCode}',
              style: GoogleFonts.poppins(fontSize: 14)),
        ],
      ),
    );
  }

  void _openAddressForm({Address? address, int? index}) {
    final nameCtrl = TextEditingController(text: address?.name);
    final phoneCtrl = TextEditingController(text: address?.phone);
    final lineCtrl = TextEditingController(text: address?.addressLine);
    final cityCtrl = TextEditingController(text: address?.city);
    final pinCtrl = TextEditingController(text: address?.pinCode);
    final stateCtrl = TextEditingController(text: address?.state);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(address == null ? 'Add Address' : 'Edit Address',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _input(nameCtrl, 'Full Name'),
              _input(phoneCtrl, 'Phone Number', kb: TextInputType.phone),
              _input(lineCtrl, 'Address (House No, Building, Area)'),
              Row(
                children: [
                  Expanded(child: _input(cityCtrl, 'City / Town')),
                  const SizedBox(width: 12),
                  Expanded(child: _input(pinCtrl, 'Pincode', kb: TextInputType.number)),
                ],
              ),
              _input(stateCtrl, 'State'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final newAddr = Address(
                      id: address?.id ?? DateTime.now().toString(),
                      name: nameCtrl.text,
                      phone: phoneCtrl.text,
                      addressLine: lineCtrl.text,
                      city: cityCtrl.text,
                      pinCode: pinCtrl.text,
                      state: stateCtrl.text,
                    );
                    setState(() {
                      if (index == null) {
                        savedAddresses.add(newAddr);
                      } else {
                        savedAddresses[index] = newAddr;
                      }
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.all(16)),
                  child: Text('SAVE ADDRESS', style: GoogleFonts.poppins(color: Colors.white)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(TextEditingController ctrl, String hint, {TextInputType kb = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: kb,
        style: GoogleFonts.poppins(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: AppColors.lightGrey.withValues(alpha: 0.3),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
