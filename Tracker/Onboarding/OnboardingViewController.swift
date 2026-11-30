//
//  OnboardingViewController.swift
//  Tracker
//
//  Created by Алик on 29.11.2026.
//

import UIKit

class OnboardingViewController: UIPageViewController {
    
    var onFinishOnboarding: (() -> Void)?
    
    
    
    private lazy var button: UIButton = {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = UIColor(resource: .blackTracker)
        config.baseForegroundColor = .white
        var attribute = AttributeContainer()
        attribute.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        config.attributedTitle = AttributedString("Вот это технологии!", attributes: attribute)
        
        
        
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 16
        button.addTarget(self, action: #selector(didTapButton), for: .touchUpInside)
        return button
    }()
    
    private lazy var pageControl: UIPageControl = {
            let control = UIPageControl()
            control.numberOfPages = arrayOfView.count
            control.currentPage = 0
            control.currentPageIndicatorTintColor = .blackTracker
            control.pageIndicatorTintColor = .blackTracker.withAlphaComponent(0.3)
            control.translatesAutoresizingMaskIntoConstraints = false
            return control
        }()
    
    private lazy var arrayOfView: [UIViewController] = [
        createOnboardingView(picture: .bg1, label: "Отслеживайте только\nто, что хотите"),
        createOnboardingView(picture: .bg2, label: "Даже если это\nне литры воды и йога")
    ]
    
    init() {
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal, options: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        dataSource = self
                delegate = self
        if let first = arrayOfView.first {
            setViewControllers([first], direction: .forward, animated: true, completion: nil)
        }
        
        setupOverlayUI()
        
    }
    
    private func createOnboardingView(picture: UIImage, label: String) -> UIViewController {
        let vc = UIViewController()
        
        let image = UIImageView(image: picture)
            image.contentMode = .scaleAspectFill
            image.clipsToBounds = true
        
        let text = UILabel()
            text.text = label
            text.font = .systemFont(ofSize: 32, weight: .bold)
            text.textColor = .blackTracker
            text.textAlignment = .center
            text.numberOfLines = 0
        
        [image, text].forEach {
        $0.translatesAutoresizingMaskIntoConstraints = false
        vc.view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            image.topAnchor.constraint(equalTo: vc.view.topAnchor),
                    image.bottomAnchor.constraint(equalTo: vc.view.bottomAnchor),
                    image.leadingAnchor.constraint(equalTo: vc.view.leadingAnchor),
                    image.trailingAnchor.constraint(equalTo: vc.view.trailingAnchor),
                    
                    text.bottomAnchor.constraint(equalTo: vc.view.safeAreaLayoutGuide.bottomAnchor, constant: -270),
                    text.leadingAnchor.constraint(equalTo: vc.view.leadingAnchor, constant: 16),
                    text.trailingAnchor.constraint(equalTo: vc.view.trailingAnchor, constant: -16)
        ])
        
        return vc
    }
    
    private func setupOverlayUI() {
        view.addSubview(button)
        view.addSubview(pageControl)
        [button, pageControl].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            button.heightAnchor.constraint(equalToConstant: 60),
            
            pageControl.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -24),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    @objc private func didTapButton() {
        UserDefaults.standard.setValue(true, forKey: Asset.UserDefaultsKeys.hasSeenOnboarding)
        onFinishOnboarding?()
    }
    
}

// MARK: - UIPageViewControllerDataSource
extension OnboardingViewController: UIPageViewControllerDataSource {
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let index = arrayOfView.firstIndex(of: viewController), index > 0 else {
            return nil
        }
        return arrayOfView[index - 1]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let index = arrayOfView.firstIndex(of: viewController), index < arrayOfView.count - 1 else {
            return nil
        }
        return arrayOfView[index + 1]
    }
}

// MARK: - UIPageViewControllerDelegate
extension OnboardingViewController: UIPageViewControllerDelegate {
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if let currentVC = pageViewController.viewControllers?.first,
           let index = arrayOfView.firstIndex(of: currentVC) {
            pageControl.currentPage = index
        }
    }
}
