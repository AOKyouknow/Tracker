//
//  NewCategoryViewController.swift
//  Tracker
//
//  Created by Алик on 30.11.2026.
//

import UIKit

final class NewCategoryViewController: UIViewController {
    
    // MARK: - Properties
    // Замыкание, через которое мы вернем введенное имя на экран списка категорий
    var onCategoryCreated: ((String) -> Void)?
    
    // MARK: - UI Elements
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Новая категория"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var textField: UITextField = {
        let field = UITextField()
        field.placeholder = "Введите название категории"
        field.backgroundColor = UIColor(red: 230/255, green: 232/255, blue: 235/255, alpha: 0.3)
        field.layer.cornerRadius = 16
        field.font = .systemFont(ofSize: 17, weight: .regular)
        field.clearButtonMode = .whileEditing // Крестик для очистки текста справа
        
        // Подводный камень №6: У стандартного UITextField текст прилипает к левому краю.
        // Чтобы сделать отступ 16pt как в Figma, добавляем пустую невидимую вьюху слева.
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        field.leftView = paddingView
        field.leftViewMode = .always
        
        // Подписываемся на каждое изменение текста (нажатие клавиши или нажатие на крестик очистки)
        field.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        field.delegate = self // Чтобы закрывать клавиатуру по кнопке Return
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()
    
    private lazy var doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Готово", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = UIColor(red: 174/255, green: 175/255, blue: 180/255, alpha: 1) // #AEAFB4 (неактивная)
        button.layer.cornerRadius = 16
        button.isEnabled = false // По умолчанию кнопка заблокирована (макет 11)
        button.addTarget(self, action: #selector(didTapDone), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }
    
    // MARK: - Actions
    @objc private func textFieldDidChange() {
        // Подводный камень №7 (Ввод одних пробелов):
        // Если пользователь нажмет пробел 3 раза, `text.isEmpty` вернет false, и кнопка станет активной,
        // хотя названия по сути нет. `.trimmingCharacters(in: .whitespacesAndNewlines)` отрезает
        // пробелы по краям и защищает от пустых категорий.
        let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let isValid = !text.isEmpty
        
        doneButton.isEnabled = isValid
        doneButton.backgroundColor = isValid
            ? UIColor(red: 26/255, green: 27/255, blue: 34/255, alpha: 1)   // #1A1B22 (активная, макет 12)
            : UIColor(red: 174/255, green: 175/255, blue: 180/255, alpha: 1) // #AEAFB4 (неактивная, макет 11)
    }
    
    @objc private func didTapDone() {
        guard let title = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return }
        onCategoryCreated?(title)
        dismiss(animated: true)
    }
    
    // MARK: - Layout
    private func setupUI() {
        view.addSubview(titleLabel)
        view.addSubview(textField)
        view.addSubview(doneButton)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            textField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            textField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            textField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            textField.heightAnchor.constraint(equalToConstant: 75),
            
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
}

// MARK: - UITextFieldDelegate
extension NewCategoryViewController: UITextFieldDelegate {
    // Хороший тон в iOS: убирать клавиатуру при нажатии на "Return" / "Готово" на клавиатуре
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}



