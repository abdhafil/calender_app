import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  _launchURL() async {
    Uri _url = Uri.parse('https://smectechnologies.com/');
    if (!await launchUrl(_url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $_url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        bool exitApp =
            await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Exit App"),
                content: const Text("Are you sure you want to exit?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text("No"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text("Yes"),
                  ),
                ],
              ),
            ) ??
            false;
        return exitApp;
      },
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Embrace the digital age with SMEC',
                style: TextStyle(
                  fontSize: 20,
                  height: 1.5,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Acquire digital leadership through SMEC',
                style: TextStyle(
                  fontSize: 30,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '''If you are looking to transform your business digitally then SMEC can be your digital partner. In this 21st century technology plays an important part in our life so adapting to the digital changes can make you prominent in your business.We have the software solution that you need to transform your business digitally. You need to transform digitally if you want to stand out in this digital era.''',
                style: TextStyle(
                  fontSize: 18.0,
                  height: 1.5,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'What we do',
                style: TextStyle(fontSize: 15, color: Colors.red),
              ),
              Text(
                'Our Services',
                style: TextStyle(
                  fontSize: 30,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Be part of the digital era through SMEC',
                style: TextStyle(
                  fontSize: 18,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'We can provide digital transformation for small-scale to large-scale industries irrespective of their industrial field.',
                style: TextStyle(
                  fontSize: 18,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildServiceBox(
                      context,
                      title: "Web & Mobile Application",
                      imagePath: "assets/images/web-appliocations.png",
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildServiceBox(
                      context,
                      title: "Industrial Automation",
                      imagePath: "assets/images/Industrial-Automation.png",
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildServiceBox(
                      context,
                      title: "Data Science & AI Solutions",
                      imagePath: "assets/images/AI-1.png",
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildServiceBox(
                      context,
                      title: "Application Services & Support",
                      imagePath: "assets/images/Application-service.png",
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),
              Center(
                child: InkWell(
                  onTap: _launchURL,
                  child: const Text(
                    'Visit Smec Technologies',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Colors.red),
                  ),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
        //   floatingActionButton: FloatingActionButton(
        //     onPressed: widget.toggleTheme,
        //     backgroundColor: isDarkMode ? Colors.yellow[700] : Colors.black,
        //     child: Icon(
        //       isDarkMode ? Icons.light_mode : Icons.dark_mode,
        //       color: isDarkMode ? Colors.black : Colors.white,
        //     ),
        //   ),
      ),
    );
  }

  Widget _buildServiceBox(
    BuildContext context, {
    required String title,
    required String imagePath,
  }) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              child: Image.asset(
                imagePath,
                fit: BoxFit.fill,
                width: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
