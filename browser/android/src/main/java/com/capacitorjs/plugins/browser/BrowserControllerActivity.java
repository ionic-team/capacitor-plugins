package com.capacitorjs.plugins.browser;

import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import androidx.activity.ComponentActivity;
import androidx.annotation.Nullable;

public class BrowserControllerActivity extends ComponentActivity {

    private boolean isFirstResume = true;

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // A recreated instance (e.g. the theme changed behind the Custom Tab) has already
        // launched its tab, so its next resume is the one that has to finish it.
        isFirstResume = savedInstanceState == null;

        if (BrowserPlugin.browserControllerListener != null) {
            BrowserPlugin.browserControllerListener.onControllerReady(this);
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        // The second resume means the Custom Tab was closed or minimized. This
        // activity is transparent, so it has to go or it would sit on top of
        // the app and swallow every touch.
        if (isFirstResume) {
            isFirstResume = false;
        } else {
            finish();
        }
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        if (intent.hasExtra("close")) {
            finish();
        }
    }

    public void open(Browser implementation, Uri url, Integer toolbarColor) {
        implementation.open(url, toolbarColor);
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        BrowserPlugin.setBrowserControllerListener(null);
    }
}
