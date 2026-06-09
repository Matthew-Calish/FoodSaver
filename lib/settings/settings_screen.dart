import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../common/widgets.dart';
import 'settings_viewmodel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();

    return Scaffold(
      appBar: secondaryScreenAppBar(context, "Ustawienia"),
      body: viewModel.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Powiadomienia o terminie ważności",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  "Przypomnij mi o produkcie na ${viewModel.notificationDays} dni przed upływem terminu.",
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        Slider(
                          value: viewModel.notificationDays.toDouble(),
                          min: 1,
                          max: 14,
                          divisions: 13,
                          label: "${viewModel.notificationDays} dni",
                          activeColor: const Color(0xFF66BB6A),
                          onChanged: (double value) {
                            viewModel.updateNotificationDays(value.toInt());
                          },
                          onChangeEnd: (double value) {
                            viewModel.saveNotificationDays(value.toInt());
                          },
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("1 dzień"),
                              Text("14 dni"),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  "Godzina powiadomienia",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Wybierz godzinę, o której chcesz otrzymywać przypomnienia.",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    title: const Text("Godzina"),
                    trailing: Text(
                      viewModel.notificationTime.format(context),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF66BB6A),
                      ),
                    ),
                    onTap: () async {
                      final TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: viewModel.notificationTime,
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: Color(0xFF66BB6A),
                                onPrimary: Colors.white,
                                onSurface: Colors.black,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        viewModel.saveNotificationTime(picked);
                      }
                    },
                  ),
                ),
                const Spacer(),
                const Center(
                  child: Text(
                    "Wersja 1.0.0",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                )
              ],
            ),
          ),
    );
  }
}
