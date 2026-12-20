import 'dart:math' as math;
import 'dart:io';
import 'package:image/image.dart' as img;
void main() {
  final im = img.decodePng(File('assets/icon/app_icon.png').readAsBytesSync())!;
  final fg = img.decodePng(File('assets/icon/app_icon_foreground.png').readAsBytesSync())!;
  int minA = 255, maxA = 0;
  for (int y=0;y<1024;y++) for (int x=0;x<1024;x++) { final p=fg.getPixel(x,y); final a=p.a.toInt(); if(a<minA)minA=a; if(a>maxA)maxA=a; }
  print('fg alpha min $minA max $maxA');
  for (final p in [[0,0],[512,512],[512,240],[820,342],[100,100],[200,700]]) {
    final px=fg.getPixel(p[0],p[1]);
    print('fg $p rgba ${px.r},${px.g},${px.b},${px.a}');
  }
  // crop lower-left ring region
  final crop = img.copyCrop(im, x: 200, y: 520, width: 320, height: 320);
  final big = img.copyResize(crop, width: 640, height: 640, interpolation: img.Interpolation.nearest);
  File('/tmp/crop_icon.png').writeAsBytesSync(img.encodePng(big));
  // sample ring around angles at radius 268
  for (int deg=0; deg<360; deg+=10) {
    final rad=deg*3.14159265/180;
    final x=(512+268* (rad*0+1) * (deg*0+1) * math.cos(rad)).round();
    final y=(512+268*math.sin(rad)).round();
    final px=im.getPixel(x,y);
    if (deg>=0) print('deg $deg (${px.r},${px.g},${px.b})');
  }
}
double _cos(double a) => _c(a);
double _sin(double a) => _c(a - 1.5707963267948966);
double _c(double a) {
  // Taylor-ish via dart:math not imported; use simple fallback
  return _cosImpl(a);
}
double _cosImpl(double x) {
  var t = 1.0; var sum=1.0;
  for (int i=1;i<12;i++){ t *= -x*x/((2*i-1)*(2*i)); sum+=t; }
  return sum;
}
