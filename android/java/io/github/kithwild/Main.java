package io.github.kithwild;

import android.app.Activity;
import android.os.Bundle;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.io.ByteArrayInputStream;
import java.io.IOException;

/** A full-screen WebView that serves the game from the APK's assets. */
public class Main extends Activity {
  // Saves belong to this address. Changing it would hide them.
  private static final String HOST = "appassets.androidplatform.net";
  private WebView web;

  @Override protected void onCreate(Bundle state) {
    super.onCreate(state);
    getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    web = new WebView(this);
    WebSettings s = web.getSettings();
    s.setJavaScriptEnabled(true);
    s.setDomStorageEnabled(true);
    s.setAllowFileAccess(false);
    web.setWebViewClient(new WebViewClient() {
      @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
        if (!HOST.equals(r.getUrl().getHost())) return null;
        String path = r.getUrl().getPath().substring(1);
        if (path.isEmpty()) path = "index.html";
        try {
          return new WebResourceResponse(type(path), null, getAssets().open(path));
        } catch (IOException e) {
          return new WebResourceResponse("text/plain", null, 404, "Not Found", null, new ByteArrayInputStream(new byte[0]));
        }
      }
      @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
        return !HOST.equals(r.getUrl().getHost()); // never leave the game
      }
    });
    setContentView(web);
    web.loadUrl("https://" + HOST + "/index.html");
  }

  private static String type(String p) {
    if (p.endsWith(".html")) return "text/html";
    if (p.endsWith(".js")) return "text/javascript"; // modules are refused under any other type
    if (p.endsWith(".css")) return "text/css";
    if (p.endsWith(".webp")) return "image/webp";
    return "application/octet-stream";
  }

  @Override public void onWindowFocusChanged(boolean focus) {
    super.onWindowFocusChanged(focus);
    if (!focus) return;
    WindowInsetsController c = getWindow().getInsetsController();
    if (c == null) return;
    c.hide(WindowInsets.Type.systemBars());
    c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
  }

  // Back works like Escape in the game, and leaves the app from the title screen.
  @Override public void onBackPressed() {
    web.evaluateJavascript(
        "window.kithwild&&window.kithwild.game.running?(dispatchEvent(new KeyboardEvent('keydown',{code:'Escape'})),1):0",
        r -> { if (!"1".equals(r)) finish(); });
  }

  // Pausing the view hides the page, which is when the game saves.
  @Override protected void onPause() { web.onPause(); super.onPause(); }
  @Override protected void onResume() { super.onResume(); web.onResume(); }
}
