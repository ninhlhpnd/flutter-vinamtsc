import 'package:flutter/material.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';

import '../../../Model/dulieucambien.dart';
import '../bocucbase.dart';

class StemNhaKinh extends StatefulWidget {
  const StemNhaKinh({super.key, required this.stream});
  final Stream<DulieuCB> stream;

  @override
  State<StemNhaKinh> createState() => _StemNhaKinhState();
}

class _StemNhaKinhState extends State<StemNhaKinh> {
  double r = 128;
  double g = 128;
  double b = 128;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,   // màu nền cho tiêu đề
        toolbarHeight: 20,              // thấp hơn mặc định
        title: const Text(
          "Nhà Kính thông minh",
          style: TextStyle(
            fontSize: 15,               // nhỏ hơn
            fontWeight: FontWeight.w600,
            color: Colors.white,        // chữ trắng nổi bật
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: Center(
              child:  BocucBase(stream: widget.stream, wide: true,)
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.grey.shade100,
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildDial("R", Colors.red, r, (val) {
                          setState(() => r = val);
                        }),
                        _buildDial("G", Colors.green, g, (val) {
                          setState(() => g = val);
                        }),
                        _buildDial("B", Colors.blue, b, (val) {
                          setState(() => b = val);
                        }),
                      ],
                    ),
                  ),
                  Container(
                    height: 50,
                    width: 100,
                    margin: const EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, r.toInt(), g.toInt(), b.toInt()),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.black26),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDial(
      String label, Color color, double value, ValueChanged<double> onChange) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: SleekCircularSlider(
            min: 0,
            max: 255,
            initialValue: value,
            appearance: CircularSliderAppearance(
              customColors: CustomSliderColors(
                progressBarColor: color,
                trackColor: color.withOpacity(0.2),
                dotColor: color,
              ),
              size: 150,
              angleRange: 270,
              startAngle: 135,
              infoProperties: InfoProperties(
                modifier: (double val) {
                  final rounded = val.toInt();
                  return '$rounded'; // chỉ số thôi, không có %
                },
              ),
            ),
            onChange: onChange,
          ),
        ),

      ],
    );
  }
}
