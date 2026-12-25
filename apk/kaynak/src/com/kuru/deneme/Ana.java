package com.kuru.deneme;
import android.app.Activity;
import android.os.Bundle;
import android.view.*;
import android.webkit.*;
import android.widget.FrameLayout;
public class Ana extends Activity {
  WebView w; boolean gece;
  void cubuk() {
    int f = View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | 0x10;
    if (!gece) f |= View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR;
    getWindow().getDecorView().setSystemUiVisibility(f);
  }
  public class Kabuk {
    @JavascriptInterface public void gece(final boolean g) {
      runOnUiThread(new Runnable() { public void run() { gece = g; cubuk(); } });
    }
  }
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    final FrameLayout k = new FrameLayout(this);
    k.setBackgroundColor(0xffffffff);
    w = new WebView(this);
    WebSettings s = w.getSettings();
    s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true);
    s.setUseWideViewPort(true); s.setLoadWithOverviewMode(true);
    s.setSupportZoom(false); s.setTextZoom(100);
    w.setOverScrollMode(View.OVER_SCROLL_NEVER);
    w.setVerticalScrollBarEnabled(false); w.setHorizontalScrollBarEnabled(false);
    w.setWebViewClient(new WebViewClient());
    w.addJavascriptInterface(new Kabuk(), "Kabuk");
    k.addView(w, new FrameLayout.LayoutParams(-1, -1));
    // klavye açılınca içerik onun üstünde kalır
    k.setOnApplyWindowInsetsListener(new View.OnApplyWindowInsetsListener() {
      public WindowInsets onApplyWindowInsets(View v, WindowInsets i) {
        v.setPadding(0, 0, 0, i.getSystemWindowInsetBottom()); return i;
      }
    });
    setContentView(k); cubuk();
    w.loadUrl("file:///android_asset/index.html");
  }
  @Override public void onBackPressed() {
    w.evaluateJavascript("window.geri?geri():false", new ValueCallback<String>() {
      public void onReceiveValue(String v) { if (!"true".equals(v)) moveTaskToBack(true); }
    });
  }
  @Override protected void onPause() { super.onPause(); w.onPause(); }
  @Override protected void onResume() { super.onResume(); w.onResume(); }
}
