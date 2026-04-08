package com.capacitor.emaillink;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.LabeledIntent;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.net.Uri;

import java.util.ArrayList;
import java.util.List;

import androidx.annotation.Nullable;

public class EmailLink {

    public void openInbox(Activity activity, String title, boolean removeText, boolean newTask) throws Exception {
        String chooserTitle = removeText ? "" : title;

        Intent emailIntent = new Intent(Intent.ACTION_VIEW, Uri.parse("mailto:"));
        PackageManager pm = activity.getPackageManager();

        List<ResolveInfo> resInfo = pm.queryIntentActivities(emailIntent, 0);
        if (resInfo.isEmpty()) {
            throw new Exception("NoEmailAppsAvailable");
        }

        ResolveInfo ri = resInfo.get(0);
        Intent intentChooser = createLaunchIntent(pm, ri, newTask);

        if (intentChooser != null) {
            Intent openInChooser = Intent.createChooser(intentChooser, chooserTitle);

            List<LabeledIntent> intentList = new ArrayList<>();
            for (int i = 1; i < resInfo.size(); i++) {
                ri = resInfo.get(i);
                String packageName = ri.activityInfo.packageName;
                Intent intent = createLaunchIntent(pm, ri, newTask);

                if (intent != null) {
                    intentList.add(new LabeledIntent(intent, packageName, ri.loadLabel(pm), ri.icon));
                }
            }

            LabeledIntent[] extraIntents = intentList.toArray(new LabeledIntent[0]);
            openInChooser.putExtra(Intent.EXTRA_INITIAL_INTENTS, extraIntents);
            setNewTaskFlag(openInChooser, newTask);
            activity.startActivity(openInChooser);
        }
    }

    public void openComposer(Activity activity, String title, boolean removeText, String to, String subject, String body, boolean encodeBody) {
        String chooserTitle = removeText ? "" : title;
        String encodedBody = encodeBody ? Uri.encode(body) : body;

        Intent send = new Intent(Intent.ACTION_SENDTO);
        String uriText = "mailto:" + Uri.encode(to) +
                "?subject=" + Uri.encode(subject) +
                "&body=" + Uri.encode(encodedBody);

        send.setData(Uri.parse(uriText));
        Intent chooserIntent = Intent.createChooser(send, chooserTitle);
        chooserIntent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        activity.startActivity(chooserIntent);
    }

    @Nullable
    private Intent createLaunchIntent(PackageManager pm, ResolveInfo resolveInfo, boolean newTask) {
        Intent launchIntent = pm.getLaunchIntentForPackage(resolveInfo.activityInfo.packageName);
        if (launchIntent != null) {
            setNewTaskFlag(launchIntent, newTask);
        }
        return launchIntent;
    }

    private void setNewTaskFlag(Intent intent, boolean newTask) {
        if (newTask) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        } else {
            intent.setFlags(intent.getFlags() & ~Intent.FLAG_ACTIVITY_NEW_TASK);
        }
    }
}
