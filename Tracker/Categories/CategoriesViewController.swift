//
//  CategoriesViewController.swift
//  Tracker
//
//  Created by Алик on 30.11.2026.
//

import UIKit

final class CategoriesViewController: UIViewController {
    
    // MARK: - Properties
    // Контроллер владеет своей ViewModel. Без неё он не может существовать.
    private let viewModel: CategoriesViewModel
    
    // MARK: - UI Elements
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Категория"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var tableView: UITableView = {
        let table = UITableView()
        table.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryCell")
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        // Подводный камень №2: Если задать cornerRadius всей таблице, при большом списке
        // скролл будет обрезаться по углам. Но в макетах практикума скругление делают ячейкам
        // (верхней и нижней), а сама таблица прозрачная.
        table.backgroundColor = .clear
        table.tableFooterView = UIView()
        table.dataSource = self
        table.delegate = self
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    private lazy var placeholderStackView: UIStackView = {
        let imageView = UIImageView(image: UIImage(named: "star_placeholder")) // Убедись, что имя ассета совпадает!
        imageView.contentMode = .scaleAspectFit
        
        let label = UILabel()
        label.text = "Привычки и события можно\nобъединить по смыслу"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 2
        
        let stack = UIStackView(arrangedSubviews: [imageView, label])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var addCategoryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Добавить категорию", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = UIColor(red: 26/255, green: 27/255, blue: 34/255, alpha: 1) // #1A1B22
        button.layer.cornerRadius = 16
        button.addTarget(self, action: #selector(didTapAddCategory), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // MARK: - Init
    // Мы убираем стандартный init() и заставляем передавать viewModel снаружи.
    init(viewModel: CategoriesViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        
        // Подводный камень №3 (Порядок вызовов!):
        // СНАЧАЛА подписываемся на обновления (bindViewModel), и ТОЛЬКО ПОТОМ запрашиваем данные (loadCategories).
        // Если сделать наоборот, данные загрузятся, замыкание выстрелит в пустоту (оно еще nil),
        // и экран останется пустым при первом открытии.
        bindViewModel()
        viewModel.loadCategories()
    }
    
    // MARK: - Binding
    private func bindViewModel() {
        // Подводный камень №4 (Retain Cycle / Утечка памяти):
        // ViewController держит сильную ссылку на viewModel.
        // viewModel держит замыкание onCategoriesUpdated.
        // Если внутри замыкания написать `self` без `[weak self]`, замыкание захватит ViewController,
        // и они будут держать друг друга вечно. Экран никогда не выгрузится из памяти!
        viewModel.onCategoriesUpdated = { [weak self] in
            guard let self else { return }
            self.updateUIState()
            self.tableView.reloadData()
        }
    }
    
    private func updateUIState() {
        // Контроллер просто спрашивает состояние у ViewModel
        let isEmpty = viewModel.categories.isEmpty
        placeholderStackView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
    
    // MARK: - Actions
    @objc private func didTapAddCategory() {
        let newCategoryVC = NewCategoryViewController()
        
        // Когда пользователь введет название на следующем экране и нажмет «Готово»,
        // мы просто передаем эту строку в нашу ViewModel.
        newCategoryVC.onCategoryCreated = { [weak self] title in
            self?.viewModel.addCategory(title: title)
        }
        present(newCategoryVC, animated: true)
    }
    
    // MARK: - Layout
    private func setupUI() {
        view.addSubview(titleLabel)
        view.addSubview(tableView)
        view.addSubview(placeholderStackView)
        view.addSubview(addCategoryButton)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(equalTo: addCategoryButton.topAnchor, constant: -16),
            
            placeholderStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            placeholderStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            addCategoryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addCategoryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addCategoryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            addCategoryButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
}

// MARK: - UITableViewDataSource
extension CategoriesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.categories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath)
        let category = viewModel.categories[indexPath.row]
        
        cell.textLabel?.text = category.title
        cell.textLabel?.font = .systemFont(ofSize: 17, weight: .regular)
        cell.backgroundColor = UIColor(red: 230/255, green: 232/255, blue: 235/255, alpha: 0.3)
        cell.selectionStyle = .none
        
        // Подводный камень №5 (Переиспользование ячеек / Reusable Cells):
        // Таблица переиспользует ячейки при скролле. Если ячейка раньше была первой (со скругленным верхом),
        // а потом стала центральной, её скругления останутся, если их явно не сбросить!
        // Поэтому мы пересчитываем maskedCorners для КАЖДОЙ ячейки при каждом вызове cellForRowAt.
        let totalRows = viewModel.categories.count
        cell.layer.masksToBounds = true
        cell.layer.cornerRadius = 16
        
        if totalRows == 1 {
            // Если элемент всего один — скругляем все 4 угла
            cell.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        } else if indexPath.row == 0 {
            // Первая ячейка — только верхние углы
            cell.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        } else if indexPath.row == totalRows - 1 {
            // Последняя ячейка — только нижние углы
            cell.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        } else {
            // Ячейки посередине — без скруглений
            cell.layer.cornerRadius = 0
        }
        
        // Спрашиваем у ViewModel, нужно ли ставить галочку
        cell.accessoryType = viewModel.isCategorySelected(at: indexPath.row) ? .checkmark : .none
        
        return cell
    }
}

// MARK: - UITableViewDelegate
extension CategoriesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75 // Высота ячейки строго по макету Figma
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Сообщаем ViewModel о выборе. ViewModel сама обновит состояние и дернет onCategorySelected.
        viewModel.selectCategory(at: indexPath.row)
        // Закрываем экран выбора категории и возвращаемся на экран создания привычки
        dismiss(animated: true)
    }
}

