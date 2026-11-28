import UIKit

enum AppRouter {
    static func initialViewController() -> UIViewController {
        LocalAuthService.shared.isSignedIn ? mainViewController() : AuthViewController()
    }

    static func showMain(on window: UIWindow) {
        replaceRoot(of: window, with: mainViewController())
    }

    static func showLogin(on window: UIWindow) {
        replaceRoot(of: window, with: AuthViewController())
    }

    private static func mainViewController() -> UIViewController {
        UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController() ?? UIViewController()
    }

    private static func replaceRoot(of window: UIWindow, with controller: UIViewController) {
        UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve) {
            window.rootViewController = controller
        }
    }
}

final class AuthViewController: UIViewController {
    private let modeControl = UISegmentedControl(items: ["Login", "Register"])
    private let nameField = makeTextField("Physician display name")
    private let emailField = makeTextField("Email address", keyboard: .emailAddress)
    private let passwordField = makeTextField("Password")
    private let confirmField = makeTextField("Confirm password")
    private let actionButton = makeButton("Login", image: "person.crop.circle.badge.checkmark")
    private let modeHint = makeLabel(style: .footnote, color: .secondaryLabel)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        configureFields()
        buildInterface()
        updateMode()
    }

    private func configureFields() {
        nameField.textContentType = .name
        emailField.textContentType = .username
        emailField.autocapitalizationType = .none
        emailField.autocorrectionType = .no
        passwordField.textContentType = .password
        passwordField.isSecureTextEntry = true
        confirmField.textContentType = .newPassword
        confirmField.isSecureTextEntry = true
        modeControl.selectedSegmentIndex = LocalAuthService.shared.hasRegisteredAccounts ? 0 : 1
        modeControl.addTarget(self, action: #selector(modeChanged), for: .valueChanged)
        actionButton.addTarget(self, action: #selector(submit), for: .touchUpInside)
    }

    private func buildInterface() {
        let symbol = UIImageView(image: UIImage(systemName: "cross.case.fill"))
        symbol.tintColor = Theme.teal
        symbol.contentMode = .scaleAspectFit
        symbol.heightAnchor.constraint(equalToConstant: 72).isActive = true

        let titleLabel = makeLabel("MediScribe", style: .largeTitle, color: Theme.navy)
        titleLabel.font = titleLabel.font.bold()
        titleLabel.textAlignment = .center
        let subtitle = makeLabel("Local clinical documentation prototype", style: .subheadline, color: .secondaryLabel)
        subtitle.textAlignment = .center
        let privacyNote = makeLabel(
            "This login is stored only on this device. It does not change app permissions, create user roles, or separate the local patient database.",
            style: .footnote,
            color: .secondaryLabel
        )
        privacyNote.textAlignment = .center

        let form = cardStack()
        [modeControl, nameField, emailField, passwordField, confirmField, actionButton, modeHint].forEach {
            form.addArrangedSubview($0)
        }
        let stack = UIStackView(arrangedSubviews: [symbol, titleLabel, subtitle, form, privacyNote])
        stack.axis = .vertical
        stack.spacing = 16
        embedInScrollView(stack)

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @objc private func modeChanged() {
        updateMode()
    }

    private func updateMode() {
        let registering = modeControl.selectedSegmentIndex == 1
        nameField.isHidden = !registering
        confirmField.isHidden = !registering
        actionButton.configuration?.title = registering ? "Register" : "Login"
        actionButton.configuration?.image = UIImage(systemName: registering ? "person.badge.plus" : "person.crop.circle.badge.checkmark")
        modeHint.text = registering
            ? "Create a local account, then continue to the same MediScribe features."
            : "Use an account previously registered on this device."
    }

    @objc private func submit() {
        dismissKeyboard()
        let email = emailField.text ?? ""
        let password = passwordField.text ?? ""

        do {
            let account: LocalAccount
            if modeControl.selectedSegmentIndex == 1 {
                guard password == confirmField.text else {
                    showAlert(title: "Passwords Do Not Match", message: "Enter the same password in both fields.")
                    return
                }
                account = try LocalAuthService.shared.register(
                    displayName: nameField.text ?? "",
                    email: email,
                    password: password
                )
            } else {
                account = try LocalAuthService.shared.signIn(email: email, password: password)
            }
            AppSettings.shared.physicianName = account.displayName
            guard let window = view.window else { return }
            AppRouter.showMain(on: window)
        } catch {
            showAlert(title: "Unable to Continue", message: error.localizedDescription)
        }
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}
