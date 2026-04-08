import Foundation
import Capacitor
import UIKit

@objc(EmailLinkPlugin)
public class EmailLinkPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "EmailLinkPlugin"
    public let jsName = "EmailLink"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "openInbox", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "openComposer", returnType: CAPPluginReturnPromise),
    ]

    private let implementation = EmailLink()

    @objc func openInbox(_ call: CAPPluginCall) {
        guard let viewController = bridge?.viewController else {
            call.reject("No view controller available")
            return
        }

        DispatchQueue.main.async {
            self.implementation.openInbox(
                requestedApp: call.getString("app"),
                title: call.getString("title") ?? "Open mail app",
                message: call.getString("message") ?? "Which app would you like to open?",
                cancelLabel: call.getString("cancelLabel") ?? "Cancel",
                removeText: call.getBool("removeText") ?? false,
                defaultEmailLabel: call.getString("defaultEmailLabel") ?? "Mail",
                viewController: viewController
            ) { result in
                switch result {
                case .success(let emailResult):
                    if let emailResult = emailResult {
                        call.resolve(["app": emailResult.app, "title": emailResult.title])
                    } else {
                        call.resolve([:])
                    }
                case .failure:
                    call.reject("No email apps available", "NoEmailAppsAvailable")
                }
            }
        }
    }

    @objc func openComposer(_ call: CAPPluginCall) {
        guard let viewController = bridge?.viewController else {
            call.reject("No view controller available")
            return
        }

        var body = call.getString("body")
        if call.getBool("encodeBody") ?? false, let rawBody = body {
            body = rawBody.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        }

        DispatchQueue.main.async {
            self.implementation.openComposer(
                requestedApp: call.getString("app"),
                title: call.getString("title") ?? "Open mail app",
                message: call.getString("message") ?? "Which app would you like to open?",
                cancelLabel: call.getString("cancelLabel") ?? "Cancel",
                removeText: call.getBool("removeText") ?? false,
                defaultEmailLabel: call.getString("defaultEmailLabel") ?? "Mail",
                to: call.getString("to"),
                cc: call.getString("cc"),
                bcc: call.getString("bcc"),
                subject: call.getString("subject"),
                body: body,
                viewController: viewController
            ) { result in
                switch result {
                case .success(let emailResult):
                    if let emailResult = emailResult {
                        call.resolve(["app": emailResult.app, "title": emailResult.title])
                    } else {
                        call.resolve([:])
                    }
                case .failure:
                    call.reject("No email apps available", "NoEmailAppsAvailable")
                }
            }
        }
    }
}
