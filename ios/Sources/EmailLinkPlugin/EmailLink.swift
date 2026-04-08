import Foundation
import UIKit

public struct EmailAppInfo {
    public let id: String
    public let title: String
    public let scheme: String
}

public struct EmailResult {
    public let app: String
    public let title: String
}

@objc public class EmailLink: NSObject {

    public static let emailApps: [EmailAppInfo] = [
        EmailAppInfo(id: "apple-mail", title: "Mail", scheme: "message://"),
        EmailAppInfo(id: "gmail", title: "Gmail", scheme: "googlegmail://"),
        EmailAppInfo(id: "inbox", title: "Inbox", scheme: "inbox-gmail://"),
        EmailAppInfo(id: "spark", title: "Spark", scheme: "readdle-spark://"),
        EmailAppInfo(id: "airmail", title: "Airmail", scheme: "airmail://"),
        EmailAppInfo(id: "outlook", title: "Outlook", scheme: "ms-outlook://"),
        EmailAppInfo(id: "yahoo", title: "Yahoo Mail", scheme: "ymail://"),
        EmailAppInfo(id: "superhuman", title: "Superhuman", scheme: "superhuman://"),
        EmailAppInfo(id: "yandex", title: "Yandex", scheme: "yandexmail://"),
        EmailAppInfo(id: "fastmail", title: "Fastmail", scheme: "fastmail://"),
        EmailAppInfo(id: "protonmail", title: "ProtonMail", scheme: "protonmail://"),
        EmailAppInfo(id: "seznamemail", title: "Email.cz", scheme: "szn-email://"),
    ]

    private static let uriParams: [String: [String: String]] = [
        "apple-mail": ["cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "gmail": ["path": "co", "to": "to", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "inbox": ["path": "co", "to": "to", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "spark": ["path": "compose", "to": "recipient", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "airmail": ["path": "compose", "to": "to", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "htmlBody"],
        "outlook": ["path": "compose", "to": "to", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "yahoo": ["path": "mail/compose", "to": "to", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "superhuman": ["path": "compose", "to": "to", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "yandex": ["path": "compose"],
        "fastmail": ["path": "mail/compose", "to": "to", "cc": "cc", "bcc": "bcc", "subject": "subject", "body": "body"],
        "protonmail": ["path": "compose"],
        "seznamemail": ["path": "mail"],
    ]

    public func getAvailableApps() -> [EmailAppInfo] {
        return EmailLink.emailApps.filter { app in
            guard let url = URL(string: app.scheme) else { return false }
            return UIApplication.shared.canOpenURL(url)
        }
    }

    public func buildComposeUrl(app: String, to: String?, cc: String?, bcc: String?, subject: String?, body: String?) -> URL? {
        guard let appParams = EmailLink.uriParams[app],
              let appInfo = EmailLink.emailApps.first(where: { $0.id == app }) else {
            return nil
        }

        let prefix = app == "apple-mail" ? "mailto:" : appInfo.scheme
        let path = app == "apple-mail" ? (to ?? "") : (appParams["path"] ?? "")

        var queryItems: [String] = []
        let fields: [(key: String, value: String?)] = [
            ("to", to), ("cc", cc), ("bcc", bcc), ("subject", subject), ("body", body)
        ]

        for field in fields {
            if let value = field.value, !value.isEmpty,
               let paramName = appParams[field.key] {
                queryItems.append("\(paramName)=\(value)")
            }
        }

        let query = queryItems.isEmpty ? "" : "?\(queryItems.joined(separator: "&"))"
        return URL(string: "\(prefix)\(path)\(query)")
    }

    public func openInbox(
        requestedApp: String?,
        title: String,
        message: String,
        cancelLabel: String,
        removeText: Bool,
        defaultEmailLabel: String,
        viewController: UIViewController,
        completion: @escaping (Result<EmailResult?, Error>) -> Void
    ) {
        // If a specific app was requested, try to open it directly
        if let appId = requestedApp,
           let appInfo = EmailLink.emailApps.first(where: { $0.id == appId }),
           let url = URL(string: appInfo.scheme),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            completion(.success(EmailResult(app: appInfo.id, title: appInfo.title)))
            return
        }

        let available = getAvailableApps()

        if available.isEmpty {
            completion(.failure(NSError(domain: "EmailLink", code: 0, userInfo: [NSLocalizedDescriptionKey: "No email apps available"])))
            return
        }

        if available.count == 1 {
            let app = available[0]
            if let url = URL(string: app.scheme) {
                UIApplication.shared.open(url)
            }
            completion(.success(EmailResult(app: app.id, title: app.title)))
            return
        }

        // Multiple apps: show action sheet
        let alert = UIAlertController(
            title: removeText ? nil : title,
            message: removeText ? nil : message,
            preferredStyle: .actionSheet
        )

        for app in available {
            let displayTitle = app.id == "apple-mail" ? defaultEmailLabel : app.title
            alert.addAction(UIAlertAction(title: displayTitle, style: .default) { _ in
                if let url = URL(string: app.scheme) {
                    UIApplication.shared.open(url)
                }
                completion(.success(EmailResult(app: app.id, title: app.title)))
            })
        }

        alert.addAction(UIAlertAction(title: cancelLabel, style: .cancel) { _ in
            completion(.success(nil))
        })

        viewController.present(alert, animated: true)
    }

    public func openComposer(
        requestedApp: String?,
        title: String,
        message: String,
        cancelLabel: String,
        removeText: Bool,
        defaultEmailLabel: String,
        to: String?,
        cc: String?,
        bcc: String?,
        subject: String?,
        body: String?,
        viewController: UIViewController,
        completion: @escaping (Result<EmailResult?, Error>) -> Void
    ) {
        // If a specific app was requested, try to open compose directly
        if let appId = requestedApp,
           let appInfo = EmailLink.emailApps.first(where: { $0.id == appId }),
           let schemeUrl = URL(string: appInfo.scheme),
           UIApplication.shared.canOpenURL(schemeUrl),
           let composeUrl = buildComposeUrl(app: appId, to: to, cc: cc, bcc: bcc, subject: subject, body: body) {
            UIApplication.shared.open(composeUrl)
            completion(.success(EmailResult(app: appInfo.id, title: appInfo.title)))
            return
        }

        let available = getAvailableApps()

        if available.isEmpty {
            completion(.failure(NSError(domain: "EmailLink", code: 0, userInfo: [NSLocalizedDescriptionKey: "No email apps available"])))
            return
        }

        if available.count == 1 {
            let app = available[0]
            if let composeUrl = buildComposeUrl(app: app.id, to: to, cc: cc, bcc: bcc, subject: subject, body: body) {
                UIApplication.shared.open(composeUrl)
            }
            completion(.success(EmailResult(app: app.id, title: app.title)))
            return
        }

        // Multiple apps: show action sheet
        let alert = UIAlertController(
            title: removeText ? nil : title,
            message: removeText ? nil : message,
            preferredStyle: .actionSheet
        )

        for app in available {
            let displayTitle = app.id == "apple-mail" ? defaultEmailLabel : app.title
            alert.addAction(UIAlertAction(title: displayTitle, style: .default) { [self] _ in
                if let composeUrl = buildComposeUrl(app: app.id, to: to, cc: cc, bcc: bcc, subject: subject, body: body) {
                    UIApplication.shared.open(composeUrl)
                }
                completion(.success(EmailResult(app: app.id, title: app.title)))
            })
        }

        alert.addAction(UIAlertAction(title: cancelLabel, style: .cancel) { _ in
            completion(.success(nil))
        })

        viewController.present(alert, animated: true)
    }
}
