import 'package:flutter/material.dart';

enum WeightType { kg, pound }

enum HeightType { cm, feetInch, meter }

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  HeightType heightType = HeightType.meter;
  WeightType weightType = WeightType.kg;

  final kgCtr = TextEditingController();
  final poundCtr = TextEditingController();
  final meterCtr = TextEditingController();
  final cmCtr = TextEditingController();
  final feetCtr = TextEditingController();
  final inchCtr = TextEditingController();

  String _bmiResult = '';
  String category= '';

  String categoryResult(double bmi) {
    if (bmi < 18.5) return "Underweight";
    if (bmi < 24.9) return "Normal";
    if (bmi < 29.9) return "Overweight";
    return "Obese";
  }

  double? meter() {
    return double.tryParse(meterCtr.text.trim());
  }

  //1m = 100cm
  double? cmToMeter() {
    final cm = double.tryParse(cmCtr.text.trim());
    if (cm == null || cm <= 0) return null;
    return cm / 100.0;
  }

  // 1inch = 0.0254 meter
  double? feetInchToMeter() {
    final feet = double.tryParse(feetCtr.text.trim());
    final inch = double.tryParse(inchCtr.text.trim());

    if (feet == null || feet <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Please enter valid feet")));
      return null;
    }

    if (inch == null || inch < 0 || inch >= 12) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Inch must be between 0 and 11.99")));
      return null;
    }

    final totalInch = feet * 12 + inch;
    return totalInch * 0.0254; // Convert inches to meters
  }


  double? poundToKg(){
    final pound = double.tryParse( poundCtr.text.trim() );
    if(pound == null || pound <= 0){
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Invalid Weight")));
      return null;
    }
    return pound/2.20462;
  }

  double? kg(){
    final kg = double.tryParse(kgCtr.text.trim());
    if(kg == null || kg <= 0){
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Invalid Weight")));
      return null;
    }
    return kg;
  }

  Color categoryColor(String? category) {
    switch (category) {
      case "Underweight":
        return Colors.blue;
      case "Normal":
        return Colors.green;
      case "Overweight":
        return Colors.orange;
      case "Obese":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _calculator() {

    double? weight = weightType == WeightType.kg ? kg() : poundToKg();

    if(weight == null){
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Please input weight")));
      return;
    }else if(weight <= 0){
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Invalid weight")));
      return;
    }

    double? m;
    if (heightType == HeightType.cm) {
      m = cmToMeter();
    } else if (heightType == HeightType.feetInch) {
      m = feetInchToMeter();
    } else {
      m = meter();
    }

    if (m == null || m <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Invalid value")));
      return;
    }

    final bmi = weight / (m * m);
    final cat = categoryResult(bmi);

    setState(() {
      _bmiResult = bmi.toStringAsFixed(1);
      category = cat;
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    kgCtr.dispose();
    poundCtr.dispose();
    meterCtr.dispose();
    cmCtr.dispose();
    feetCtr.dispose();
    inchCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("BMI Calculator")),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [

          SegmentedButton<WeightType>(
            segments: [
              const ButtonSegment<WeightType>(
                value: WeightType.kg,
                label: Text("KG"),
              ),
              const ButtonSegment<WeightType>(
                value: WeightType.pound,
                label: Text("Pound"),
              ),

            ],
            selected: {weightType},
            onSelectionChanged: (value) =>
                setState(() => weightType = value.first),
          ),
          const SizedBox(height: 16),

          if(weightType == WeightType.kg)...[
            TextFormField(
              controller: kgCtr,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Weight (KG)",
                helperText: '',
                border: OutlineInputBorder(),
              ),
            ),
          ]else...[
            TextFormField(
              controller: poundCtr,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Weight (Pound)",
                helperText: '',
                border: OutlineInputBorder(),
              ),
            ),
          ],


          const SizedBox(height: 16),

          Text(
            "Height Unit",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SegmentedButton<HeightType>(
            segments: [
              const ButtonSegment<HeightType>(
                value: HeightType.meter,
                label: Text("Meter"),
              ),
              const ButtonSegment<HeightType>(
                value: HeightType.cm,
                label: Text("CM"),
              ),
              const ButtonSegment<HeightType>(
                value: HeightType.feetInch,
                label: Text("Feet/Inch"),
              ),
            ],
            selected: {heightType},
            onSelectionChanged: (value) =>
                setState(() => heightType = value.first),
          ),
          const SizedBox(height: 16),

          if (heightType == HeightType.meter) ...[
            TextFormField(
              controller: meterCtr,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Meter (m)",
                helperText: '',
                border: OutlineInputBorder(),
              ),
            ),
          ] else if (heightType == HeightType.cm) ...[
            TextFormField(
              controller: cmCtr,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Height (cm)",
                helperText: '',
                border: OutlineInputBorder(),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: feetCtr,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: "Height Feet (')",
                      helperText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: inchCtr,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Height Inch (")',
                      helperText: 'Enter between 0 and 11.99',
                      border: OutlineInputBorder(),
                    ),
                  ),

                ),
              ],
            ),
          ],

          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _calculator,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
            child: Text("Show Result"),
          ),
          const SizedBox(height: 16),



          Card(
            color: categoryColor(category).withOpacity(0.9),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Text("Your BMI", style: TextStyle(fontSize: 20, color: Colors.white70)),
                  SizedBox(height: 8),
                  Text(_bmiResult, style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 6),
                  // Text(category, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white)),
                  if (category.isNotEmpty)
                    Chip(
                      label: Text(
                        category,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      backgroundColor: categoryColor(category),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),


                ],

              ),
            ),
          ),
          const SizedBox(height: 16,),
          ElevatedButton.icon(
            onPressed: () {
              kgCtr.clear();
              poundCtr.clear();
              meterCtr.clear();
              cmCtr.clear();
              feetCtr.clear();
              inchCtr.clear();
              setState(() {
                _bmiResult = '';
                category = '';
              });
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48), // 👈 full width & min height 48dp
              backgroundColor: Colors.grey,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
            icon: Icon(Icons.refresh),
            label: Text("Reset"),
          ),


        ],
      ),
    );
  }
}
