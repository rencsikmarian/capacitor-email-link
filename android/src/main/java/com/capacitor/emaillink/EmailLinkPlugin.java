package com.capacitor.emaillink;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "EmailLink")
public class EmailLinkPlugin extends Plugin {

    private final EmailLink implementation = new EmailLink();

    @PluginMethod
    public void openInbox(PluginCall call) {
        try {
            implementation.openInbox(
                getActivity(),
                call.getString("title", "What app would you like to open?"),
                Boolean.TRUE.equals(call.getBoolean("removeText", false)),
                Boolean.TRUE.equals(call.getBoolean("newTask", true))
            );
            JSObject result = new JSObject();
            result.put("app", "chooser");
            result.put("title", "Email");
            call.resolve(result);
        } catch (Exception e) {
            call.reject("No email apps available", "NoEmailAppsAvailable");
        }
    }

    @PluginMethod
    public void openComposer(PluginCall call) {
        try {
            implementation.openComposer(
                getActivity(),
                call.getString("title", "What app would you like to open?"),
                Boolean.TRUE.equals(call.getBoolean("removeText", false)),
                call.getString("to", ""),
                call.getString("subject", ""),
                call.getString("body", ""),
                Boolean.TRUE.equals(call.getBoolean("encodeBody", false))
            );
            JSObject result = new JSObject();
            result.put("app", "chooser");
            result.put("title", "Email");
            call.resolve(result);
        } catch (Exception e) {
            call.reject("Failed to open email composer");
        }
    }
}
