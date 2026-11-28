import UIKit

enum Theme {
    static let navy = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.78, green: 0.88, blue: 1.0, alpha: 1)
            : UIColor(red: 0.05, green: 0.18, blue: 0.32, alpha: 1)
    }
    static let teal = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.18, green: 0.76, blue: 0.71, alpha: 1)
            : UIColor(red: 0.05, green: 0.55, blue: 0.52, alpha: 1)
    }
    static let background = UIColor.systemGroupedBackground
    static let cornerRadius: CGFloat = 14
}

extension UIViewController {
    func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion?() })
        present(alert, animated: true)
    }

    func embedInScrollView(_ content: UIStackView) {
        let scroll = UIScrollView()
        let container = UIView()
        if let tabBar = tabBarController?.tabBar {
            additionalSafeAreaInsets.bottom = tabBar.bounds.height + 8
        }
        view.addSubview(scroll)
        scroll.addSubview(container)
        container.addSubview(content)
        [scroll, container, content].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            container.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            container.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            container.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            content.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            content.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            content.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            content.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -24)
        ])
    }
}

func makeLabel(_ text: String = "", style: UIFont.TextStyle = .body, color: UIColor = .label) -> UILabel {
    let label = UILabel()
    label.text = text
    label.font = .preferredFont(forTextStyle: style)
    label.textColor = color
    label.numberOfLines = 0
    return label
}

func makeTextField(_ placeholder: String, keyboard: UIKeyboardType = .default) -> UITextField {
    let field = UITextField()
    field.placeholder = placeholder
    field.borderStyle = .roundedRect
    field.keyboardType = keyboard
    field.autocorrectionType = .no
    return field
}

func makeButton(_ title: String, image: String? = nil) -> UIButton {
    var config = UIButton.Configuration.filled()
    config.title = title
    config.baseBackgroundColor = Theme.teal
    config.cornerStyle = .medium
    if let image { config.image = UIImage(systemName: image); config.imagePadding = 8 }
    let button = UIButton(configuration: config)
    button.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
    return button
}

func cardStack() -> UIStackView {
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 12
    stack.isLayoutMarginsRelativeArrangement = true
    stack.directionalLayoutMargins = .init(top: 16, leading: 16, bottom: 16, trailing: 16)
    stack.backgroundColor = .secondarySystemGroupedBackground
    stack.layer.cornerRadius = Theme.cornerRadius
    return stack
}

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .secondarySystemBackground
        appearance.stackedLayoutAppearance.selected.iconColor = Theme.teal
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: Theme.teal]
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.isTranslucent = false
        tabBar.tintColor = Theme.teal
        viewControllers?.compactMap { $0 as? UINavigationController }.forEach {
            $0.navigationBar.prefersLargeTitles = true
            $0.navigationBar.tintColor = Theme.teal
            $0.navigationBar.titleTextAttributes = [.foregroundColor: Theme.navy]
            $0.navigationBar.largeTitleTextAttributes = [.foregroundColor: Theme.navy]
        }
    }
}
