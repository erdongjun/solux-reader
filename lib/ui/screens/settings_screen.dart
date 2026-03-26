import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSection('主题设置', [
                _buildThemeSelector(themeProvider),
                _buildFontSizeSlider(themeProvider),
                _buildLineHeightSlider(themeProvider),
              ]),
              const SizedBox(height: 16),
              _buildSection('其他', [
                Builder(
                  builder: (context) =>
                      _buildResetButton(context, themeProvider),
                ),
              ]),
              const SizedBox(height: 16),
              _buildSection('其他', [
                Builder(
                  builder: (context) =>
                      _buildResetButton(context, themeProvider),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSelector(ThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('选择主题'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: AppThemeMode.values.map((mode) {
              final isSelected = themeProvider.themeMode == mode;
              return ChoiceChip(
                label: Text(_getThemeName(mode)),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    themeProvider.setThemeMode(mode);
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getThemeName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.dark:
        return '深色';
      case AppThemeMode.warm:
        return '暖色';
      case AppThemeMode.eyeCare:
        return '护眼';
      default:
        return '亮色';
    }
  }

  Widget _buildFontSizeSlider(ThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('字体大小'),
              Text('${themeProvider.fontSize.toInt()}'),
            ],
          ),
          Slider(
            value: themeProvider.fontSize,
            min: 12,
            max: 32,
            divisions: 20,
            label: '${themeProvider.fontSize.toInt()}',
            onChanged: (value) {
              themeProvider.setFontSize(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLineHeightSlider(ThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('行高'),
              Text('${themeProvider.lineHeight.toStringAsFixed(1)}'),
            ],
          ),
          Slider(
            value: themeProvider.lineHeight,
            min: 1.2,
            max: 2.0,
            divisions: 8,
            label: themeProvider.lineHeight.toStringAsFixed(1),
            onChanged: (value) {
              themeProvider.setLineHeight(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMarginSlider(
    ThemeProvider themeProvider,
    String label,
    double min,
    double max,
    double value,
    Function(double) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label), Text('${value.toInt()}')],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) / 4).toInt(),
            label: '${value.toInt()}',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton(BuildContext context, ThemeProvider themeProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('重置设置'),
              content: const Text('确定要重置所有设置吗？'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: () {
                    themeProvider.resetToDefaults();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('设置已重置')));
                  },
                  child: const Text('确定'),
                ),
              ],
            ),
          );
        },
        child: const Text('恢复默认设置'),
      ),
    );
  }
}
