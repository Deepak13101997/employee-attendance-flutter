import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_helper.dart';
import '../../shared/stat_card.dart';
import '../auth/auth_provider.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch = DashboardProvider மாறும்போதெல்லாம் இந்த build மீண்டும் ஓடும்
    final dash = context.watch<DashboardProvider>();
    final s = dash.stats;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: dash.load, // கீழே இழுத்தால் refresh
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  // ---- இன்றைய attendance % பெரிய அட்டை ----
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(DateHelper.pretty(DateTime.now()),
                                  style: Theme.of(context).textTheme.bodyMedium),
                              const SizedBox(height: 6),
                              Text("Today's attendance", style: Theme.of(context).textTheme.titleMedium),
                              Text('${s.present + s.half} of ${s.total} employees',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 76,
                          width: 76,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox.expand(
                                child: CircularProgressIndicator(
                                  value: (s.pct / 100).clamp(0.0, 1.0),
                                  strokeWidth: 8,
                                  backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.12),
                                ),
                              ),
                              Text('${s.pct}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ---- 2 நெடுவரிசை grid ----
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true, // ListView-க்குள் இருப்பதால் தேவையான உயரம் மட்டும்
                    physics: const NeverScrollableScrollPhysics(), // scroll-ஐ வெளி ListView கையாளும்
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      StatCard(title: 'Total', value: '${s.total}', icon: Icons.groups, color: Colors.indigo),
                      StatCard(title: 'Present', value: '${s.present}', icon: Icons.check_circle, color: Colors.green),
                      StatCard(title: 'Absent', value: '${s.absent}', icon: Icons.cancel, color: Colors.red),
                      StatCard(title: 'Half Day', value: '${s.half}', icon: Icons.timelapse, color: Colors.orange),
                      StatCard(title: 'Late', value: '${s.late}', icon: Icons.alarm, color: Colors.deepPurple),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ---- மாதச் சுருக்கம் ----
                  Card.filled(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('This month (${s.month})', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          _line('Present days', '${s.mPresent}'),
                          _line('Half days', '${s.mHalf}'),
                          _line('Absent days', '${s.mAbsent}'),
                          _line('Late entries', '${s.mLate}'),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: (s.mPct / 100).clamp(0.0, 1.0),
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 6),
                          Text('Attendance ${s.mPct}%'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))],
        ),
      );
}
