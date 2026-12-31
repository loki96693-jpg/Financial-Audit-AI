import 'package:flutter/material.dart';

void main() {
  runApp(const CloudStarterApp());
}

class CloudStarterApp extends StatelessWidget {
  const CloudStarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cloud Web + Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      home: const StarterHomePage(),
    );
  }
}

class StarterHomePage extends StatelessWidget {
  const StarterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Web + Mobile Starter')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.rocket_launch_outlined, size: 64),
                const SizedBox(height: 20),
                Text(
                  'ระบบพัฒนาโปรแกรมพร้อมใช้งาน',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'โครงสร้างเริ่มต้นสำหรับเว็บไซต์และแอป Android '
                  'ใช้ Flutter และ GitHub Actions เพื่อ Build อัตโนมัติ',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                const _FeatureTile(
                  icon: Icons.language,
                  title: 'Web',
                  subtitle: 'Build เป็นเว็บไซต์ด้วย Flutter Web',
                ),
                const _FeatureTile(
                  icon: Icons.phone_android,
                  title: 'Android',
                  subtitle: 'Build เป็นไฟล์ APK สำหรับติดตั้ง',
                ),
                const _FeatureTile(
                  icon: Icons.cloud_done_outlined,
                  title: 'Cloud CI',
                  subtitle: 'ทุกครั้งที่ Push โค้ด GitHub Actions จะทดสอบและ Build',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}
