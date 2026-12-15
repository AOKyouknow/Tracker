//
//  EditHabitViewController.swift
//  Tracker
//
//  Created by Алик on 14.12.2026.
//

import UIKit

protocol EditHabitViewControllerDelegate: AnyObject {
    func didUpdateTracker(_ tracker: Tracker, toCategory categoryTitle: String)
}

final class EditHabitViewController: UIViewController, ScheduleViewControllerDelegate {
    
    // MARK: - Properties
    weak var delegate: EditHabitViewControllerDelegate?
    
    private let tracker: Tracker
    private var selectedCategory: String?
    private var savedDays: Set<WeekDay>
    private var selectedEmoji: String
    private var selectedColor: UIColor
    private let completedDaysCount: Int
    
    // MARK: - Init
    init(tracker: Tracker, categoryTitle: String?, completedDaysCount: Int) {
        self.tracker = tracker
        self.selectedCategory = categoryTitle
        self.savedDays = tracker.schedule
        self.selectedEmoji = tracker.emoji
        self.selectedColor = tracker.color
        self.completedDaysCount = completedDaysCount
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI Elements
    private lazy var titleLabel: UILabel = {
        let title = UILabel()
        title.text = "Редактирование привычки"
        title.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        title.translatesAutoresizingMaskIntoConstraints = false
        return title
    }()
    
    private lazy var daysCountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = .blackTracker
        label.textAlignment = .center
        label.text = String.localizedStringWithFormat(
            NSLocalizedString("daysCount", comment: ""),
            completedDaysCount
        )
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.text = tracker.title
        textField.placeholder = NSLocalizedString("newHabit.textField.placeholder", comment: "")
        textField.layer.cornerRadius = 16
        textField.borderStyle = .none
        textField.backgroundColor = .backgroundGray.withAlphaComponent(0.3)
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private lazy var tableView: UITableView = {
        let table = UITableView()
        table.delegate = self
        table.dataSource = self
        table.layer.cornerRadius = 16
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    private lazy var cancelButton: UIButton = {
        let button = UIButton()
        var configuration = UIButton.Configuration.plain()
        var attributeContainer = AttributeContainer()
        attributeContainer.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        let cancelText = NSLocalizedString("newHabit.cancelButton", comment: "")
        configuration.attributedTitle = AttributedString(cancelText, attributes: attributeContainer)
        configuration.baseForegroundColor = .redForCancelButton
        configuration.background.cornerRadius = 16
        configuration.background.strokeColor = .redForCancelButton
        configuration.background.strokeWidth = 1.0
        
        button.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        button.configuration = configuration
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private lazy var saveButton: UIButton = {
        let button = UIButton()
        var configuration = UIButton.Configuration.filled()
        configuration.baseBackgroundColor = .blackTracker
        configuration.baseForegroundColor = .systemBackground
        configuration.background.cornerRadius = 16
        
        var attributeContainer = AttributeContainer()
        attributeContainer.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        configuration.attributedTitle = AttributedString("Сохранить", attributes: attributeContainer)
        
        button.configuration = configuration
        button.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private lazy var buttonStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [cancelButton, saveButton])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var emojiCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 5
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.isScrollEnabled = false
        collection.dataSource = self
        collection.delegate = self
        collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "emojiCell")
        collection.register(UICollectionViewListCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "header")
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()
    
    private lazy var colorsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 5
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.isScrollEnabled = false
        collection.dataSource = self
        collection.delegate = self
        collection.register(ColorCollectionViewCell.self, forCellWithReuseIdentifier: "colorCell")
        collection.register(UICollectionViewListCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "headerColors")
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()
    
    private lazy var scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        return scroll
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Lifecycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Methods
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        [titleLabel, daysCountLabel, textField, tableView, emojiCollectionView, colorsCollectionView, buttonStackView]
            .forEach { contentView.addSubview($0) }
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            daysCountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            daysCountLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            textField.topAnchor.constraint(equalTo: daysCountLabel.bottomAnchor, constant: 40),
            textField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            textField.heightAnchor.constraint(equalToConstant: 75),
            
            tableView.topAnchor.constraint(equalTo: textField.bottomAnchor, constant: 24),
            tableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            tableView.heightAnchor.constraint(equalToConstant: 150),
            
            emojiCollectionView.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 50),
            emojiCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            emojiCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            emojiCollectionView.heightAnchor.constraint(equalToConstant: 204),
            
            colorsCollectionView.topAnchor.constraint(equalTo: emojiCollectionView.bottomAnchor, constant: 34),
            colorsCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            colorsCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            colorsCollectionView.heightAnchor.constraint(equalToConstant: 204),
            
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            buttonStackView.topAnchor.constraint(equalTo: colorsCollectionView.bottomAnchor, constant: 40),
            buttonStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            buttonStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            buttonStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            buttonStackView.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func goToSheduleViewController() {
        let vc = ScheduleViewController()
        vc.delegate = self
        vc.selectedDays = self.savedDays
        self.present(vc, animated: true)
    }
    
    private func goToCategoriesScreen() {
        let viewModel = CategoriesViewModel(selectedCategoryTitle: selectedCategory)
        viewModel.onCategorySelected = { [weak self] categoryTitle in
            guard let self = self else { return }
            self.selectedCategory = categoryTitle
            self.tableView.reloadData()
        }
        let categoriesVC = CategoriesViewController(viewModel: viewModel)
        present(categoriesVC, animated: true)
    }
    
    func didSelectDays(_ days: Set<WeekDay>) {
        self.savedDays = days
        tableView.reloadData()
        updateSaveButtonState()
    }
    
    private func updateSaveButtonState() {
        let trimmedText = textField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        let isFormValid = !trimmedText.isEmpty && !savedDays.isEmpty
        
        var configuration = saveButton.configuration
        configuration?.baseBackgroundColor = isFormValid ? .blackTracker : .grayTracker
        saveButton.configuration = configuration
        saveButton.isEnabled = isFormValid
    }
    
    // MARK: - Actions
    @objc private func cancelButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func saveButtonTapped() {
        guard let trackerName = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trackerName.isEmpty,
              !savedDays.isEmpty else {
            return
        }
        
        let updatedTracker = Tracker(
            id: tracker.id,
            title: trackerName,
            color: selectedColor,
            emoji: selectedEmoji,
            schedule: savedDays
        )
        
        let withoutCategoryText = NSLocalizedString("newHabit.noCategory", comment: "")
        delegate?.didUpdateTracker(updatedTracker, toCategory: selectedCategory ?? withoutCategoryText)
        dismiss(animated: true)
    }
    
    @objc private func textFieldDidChange() {
        updateSaveButtonState()
    }
}

// MARK: - UITableViewDelegate
extension EditHabitViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            goToCategoriesScreen()
        } else {
            goToSheduleViewController()
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let isLastRow = indexPath.row == 1
        cell.separatorInset = isLastRow
        ? UIEdgeInsets(top: 0, left: tableView.bounds.width, bottom: 0, right: 0)
        : UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
    }
}

// MARK: - UITableViewDataSource
extension EditHabitViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        
        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = .backgroundGray.withAlphaComponent(0.3)
        cell.backgroundConfiguration = background
        
        var configuration = UIListContentConfiguration.subtitleCell()
        configuration.textProperties.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        configuration.textProperties.color = .blackTracker
        configuration.secondaryTextProperties.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        configuration.secondaryTextProperties.color = .grayTracker
        configuration.imageToTextPadding = 2
        
        if indexPath.row == 0 {
            configuration.text = NSLocalizedString("newHabit.table.category", comment: "")
            configuration.secondaryText = selectedCategory
        } else {
            configuration.text = NSLocalizedString("newHabit.table.schedule", comment: "")
            if savedDays.isEmpty {
                configuration.secondaryText = nil
            } else if Set(WeekDay.allCases).isSubset(of: savedDays) {
                configuration.secondaryText = NSLocalizedString("newHabit.table.everyDay", comment: "")
            } else {
                let shortNames = WeekDay.allCases
                    .filter { savedDays.contains($0) }
                    .map { $0.shortName }
                configuration.secondaryText = shortNames.joined(separator: ", ")
            }
        }
        
        cell.contentConfiguration = configuration
        cell.accessoryType = .disclosureIndicator
        cell.selectionStyle = .none
        cell.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        cell.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }
}

// MARK: - UICollectionViewDataSource
extension EditHabitViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView == emojiCollectionView ? Asset.emojiArray.count : Asset.colorHexes.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == emojiCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "emojiCell", for: indexPath)
            let emojiItem = Asset.emojiArray[indexPath.item]
            
            var content = UIListContentConfiguration.cell()
            content.text = emojiItem
            content.textProperties.font = UIFont.systemFont(ofSize: 32, weight: .bold)
            content.textProperties.alignment = .center
            content.directionalLayoutMargins = .zero
            cell.contentConfiguration = content
            
            var background = UIBackgroundConfiguration.listPlainCell()
            background.backgroundColor = (emojiItem == selectedEmoji) ? .backgroundGray : .clear
            background.cornerRadius = 16
            cell.backgroundConfiguration = background
            return cell
        } else {
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "colorCell", for: indexPath) as? ColorCollectionViewCell else {
                return UICollectionViewCell()
            }
            let hex = Asset.colorHexes[indexPath.item]
            let color = UIColor(hex: hex)
            cell.configure(with: color)
            cell.setSelected(color == selectedColor, color: color)
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if collectionView == emojiCollectionView {
            let view = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "header", for: indexPath) as? UICollectionViewListCell ?? UICollectionViewListCell()
            var configuration = UIListContentConfiguration.plainHeader()
            configuration.text = "Emoji"
            configuration.textProperties.color = .blackTracker
            configuration.textProperties.font = UIFont.systemFont(ofSize: 19, weight: .bold)
            configuration.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 0, leading: 28, bottom: 0, trailing: 0)
            view.contentConfiguration = configuration
            return view
        } else {
            let view = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "headerColors", for: indexPath) as? UICollectionViewListCell ?? UICollectionViewListCell()
            var configuration = UIListContentConfiguration.plainHeader()
            configuration.text = NSLocalizedString("newHabit.headerColors", comment: "")
            configuration.textProperties.color = .blackTracker
            configuration.textProperties.font = UIFont.systemFont(ofSize: 19, weight: .bold)
            configuration.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 0, leading: 28, bottom: 0, trailing: 0)
            view.contentConfiguration = configuration
            return view
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension EditHabitViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let itemsPerRow: CGFloat = 6
        let horizontalInsets: CGFloat = 2 * 29
        let interItemSpacing: CGFloat = 5 * (itemsPerRow - 1)
        let availableWidth = collectionView.frame.width - horizontalInsets - interItemSpacing
        let place = availableWidth / itemsPerRow
        return CGSize(width: place, height: place)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 31, left: 29, bottom: 31, right: 29)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        CGSize(width: collectionView.frame.width, height: 18)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        switch collectionView {
        case emojiCollectionView:
            selectedEmoji = Asset.emojiArray[indexPath.item]
            emojiCollectionView.reloadData()
        case colorsCollectionView:
            let hex = Asset.colorHexes[indexPath.item]
            selectedColor = UIColor(hex: hex)
            colorsCollectionView.reloadData()
        default:
            break
        }
        updateSaveButtonState()
    }
}
