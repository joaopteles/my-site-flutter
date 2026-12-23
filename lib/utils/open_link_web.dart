// ignore: deprecated_member_use
import 'dart:html' as html;

bool openLink(String url) {
  html.window.open(url, '_blank', 'noopener,noreferrer');
  return true;
}
