//
//  ViewController.swift
//  Tracker
//
//  Created by Алик on 22.10.2026.
//

import UIKit

final class TrackersViewController: UIViewController, TrackerCellDelegate, TrackersCreationViewControllerDelegate {
    
    // MARK: - Properties
    
    var categories: [TrackerCategory] = []
    var visibleCategories: [TrackerCategory] = []
    var completedTrackers: Set<TrackerRecord> = []
    var currentDate: Date = Date()
    private var currentFilter: TrackerFilter = .all
    private let trackerStore = TrackerStore()
    private let trackerCategoryStore = TrackerCategoryStore()
    private let trackerRecordStore = TrackerRecordStore()
    
    // MARK: - UI Elements
    
    private lazy var navBarItem: UIBarButtonItem = {
        let navBarItem = UIBarButtonItem()
        navBarItem.image = UIImage(resource: .plus)
        navBarItem.tintColor = .blackTracker
        navBarItem.target = self
        navBarItem.action = #selector(plusButtonTapped)
        return navBarItem
    }()
    
    private var titleOfTab: UILabel = {
        let titleOfTab = UILabel()
        titleOfTab.text = NSLocalizedString("trackers.titleOfTab", comment: "")
        titleOfTab.font = UIFont.systemFont(ofSize: CGFloat(Asset.Font.sizeOfTitle), weight: .bold)
        titleOfTab.translatesAutoresizingMaskIntoConstraints = false
        
        return titleOfTab
    }()
    
    let trackersEmptyLogo: UIImageView = {
        let trackersEmptyLogo = UIImageView(image: .trackersEmptyLogo)
        trackersEmptyLogo.translatesAutoresizingMaskIntoConstraints = false
        return trackersEmptyLogo
    }()
    
    let titleForTrackersEmptyLogo: UILabel = {
        let titleForTrackersEmptyLogo = UILabel()
        titleForTrackersEmptyLogo.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        titleForTrackersEmptyLogo.text = NSLocalizedString("trackers.titleForTrackersEmptyLogo", comment: "")
        titleForTrackersEmptyLogo.translatesAutoresizingMaskIntoConstraints = false
        return titleForTrackersEmptyLogo
    }()
    
    private lazy var datePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.locale = Locale(identifier: "de_CH")
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        datePicker.backgroundColor = .datePicker
        
        datePicker.layer.masksToBounds = true
        datePicker.overrideUserInterfaceStyle = .light
        datePicker.tintColor = .black
        datePicker.layer.cornerRadius = 8
        
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        return datePicker
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 9
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        
        collectionView.register(TrackerCollectionViewCell.self, forCellWithReuseIdentifier: "TrackerCell")
        
        collectionView.register(
            TrackerSectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerSectionHeaderView.reuseIdentifier
        )
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    private lazy var emptyLogoTextStackView: UIStackView = {
        let emptyLogoTextStackView = UIStackView(arrangedSubviews: [trackersEmptyLogo, titleForTrackersEmptyLogo])
        emptyLogoTextStackView.axis = .vertical
        emptyLogoTextStackView.spacing = 8
        emptyLogoTextStackView.alignment = .center
        emptyLogoTextStackView.translatesAutoresizingMaskIntoConstraints = false
        return emptyLogoTextStackView
    }()
    
    private lazy var searchController = UISearchController(searchResultsController: nil)
    
    private lazy var filtersButton: UIButton = {
        let button = UIButton()
        var configuration = UIButton.Configuration.filled()
        configuration.baseBackgroundColor = .blueTracker
        configuration.baseForegroundColor = .white
        var attributeContainer = AttributeContainer()
        attributeContainer.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        let localizedText = NSLocalizedString("filtersButton", comment: "")
        configuration.attributedTitle = AttributedString(localizedText, attributes: attributeContainer)
        configuration.background.cornerRadius = 16
        
        button.configuration = configuration
        button.addTarget(self, action: #selector(filterButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        trackerStore.delegate = self
        trackerCategoryStore.delegate = self
        trackerRecordStore.delegate = self
        searchController.searchResultsUpdater = self
        
        loadInitialData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsService.shared.report(event: .open, screen: .main)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        AnalyticsService.shared.report(event: .close, screen: .main)
    }
    
    // MARK: - Private Methods
    
    private func loadInitialData() {
        categories = trackerCategoryStore.categories
        completedTrackers = Set((try? trackerRecordStore.fetchRecords()) ?? [])
        filterTrackersByDate()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        navigationItem.leftBarButtonItem = navBarItem
        navigationItem.searchController = searchController
        
        let datePickerBarButtonItem = UIBarButtonItem(customView: datePicker)
        navigationItem.rightBarButtonItem = datePickerBarButtonItem
        
        title = NSLocalizedString("trackers.titleOfTab", comment: "")
        
        if let navigationBar = navigationController?.navigationBar {
            navigationBar.prefersLargeTitles = true
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 34, weight: .bold),
                .foregroundColor: UIColor.blackTracker
            ]
            navigationBar.largeTitleTextAttributes = attributes
        }
        
        searchController.searchBar.placeholder = NSLocalizedString("trackers.searchController.placeholder", comment: "")
        
        view.addSubview(emptyLogoTextStackView)
        view.addSubview(collectionView)
        view.addSubview(filtersButton)
        
        NSLayoutConstraint.activate([
            trackersEmptyLogo.widthAnchor.constraint(equalToConstant: 80),
            trackersEmptyLogo.heightAnchor.constraint(equalToConstant: 80),
            emptyLogoTextStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLogoTextStackView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyLogoTextStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            emptyLogoTextStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            filtersButton.heightAnchor.constraint(equalToConstant: 50),
            filtersButton.widthAnchor.constraint(equalToConstant: 114),
            filtersButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filtersButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }
    
    private func updateTracker(_ tracker: Tracker, titleOfCategory: String) {
        do {
            var categoryCoreData = try trackerCategoryStore.fetchCategoryCoreData(with: titleOfCategory)
            
            if categoryCoreData == nil {
                try trackerCategoryStore.addNewCategory(title: titleOfCategory)
                categoryCoreData = try trackerCategoryStore.fetchCategoryCoreData(with: titleOfCategory)
            }
            
            guard let category = categoryCoreData else { return }
            try trackerStore.updateTracker(tracker, to: category)
        } catch {
            print("Ошибка при сохранении трекера: \(error)")
        }
    }
    
    private func addTracker(_ tracker: Tracker, titleOfCategory: String) {
        do {
            var categoryCoreData = try trackerCategoryStore.fetchCategoryCoreData(with: titleOfCategory)
            
            if categoryCoreData == nil {
                try trackerCategoryStore.addNewCategory(title: titleOfCategory)
                categoryCoreData = try trackerCategoryStore.fetchCategoryCoreData(with: titleOfCategory)
            }
            
            guard let category = categoryCoreData else { return }
            try trackerStore.addNewTracker(tracker, to: category)
        } catch {
            print("Ошибка при сохранении трекера: \(error)")
        }
    }
    
    private func trackerCompletion(id: UUID) {
        AnalyticsService.shared.report(event: .click, screen: .main, item: .track)
        let dateOnly = Calendar.current.startOfDay(for: currentDate)
        let record = TrackerRecord(trackerId: id, date: dateOnly)
        
        do {
            if completedTrackers.contains(where: { $0.trackerId == id && Calendar.current.isDate($0.date, inSameDayAs: dateOnly) }) {
                try trackerRecordStore.deleteRecord(record)
            } else {
                try trackerRecordStore.addRecord(record)
            }
        } catch {
            print("Ошибка при обновлении выполнения трекера: \(error)")
        }
    }
    
    private func filterTrackersByDate() {
        let calendar = Calendar.current
        let weekDayNumber = calendar.component(.weekday, from: currentDate)
        guard let currentWeekDay = getWeekDay(from: weekDayNumber) else {
            return
        }
        
        let searchText = (searchController.searchBar.text ?? "").lowercased()
        var hasTrackersOnSelectedDate = false
        
        visibleCategories = categories.map { category in
            let filteredTrackers = category.trackers.filter { tracker in
                guard tracker.schedule.contains(currentWeekDay) else { return false }
                hasTrackersOnSelectedDate = true
                
                let matchesSearch = searchText.isEmpty || tracker.title.lowercased().contains(searchText)
                guard matchesSearch else { return false }
                
                switch currentFilter {
                case .all, .today:
                    return true
                case .completed:
                    return completedTrackers.contains { record in
                        record.trackerId == tracker.id && calendar.isDate(record.date, inSameDayAs: currentDate)
                    }
                case .uncompleted:
                    return !completedTrackers.contains { record in
                        record.trackerId == tracker.id && calendar.isDate(record.date, inSameDayAs: currentDate)
                    }
                }
            }
            return TrackerCategory(title: category.title, trackers: filteredTrackers)
        }.filter { !$0.trackers.isEmpty }
        
        filtersButton.isHidden = !hasTrackersOnSelectedDate
        
        collectionView.reloadData()
        reloadPlaceholder(hasTrackersOnSelectedDate: hasTrackersOnSelectedDate)
    }
    
    func getWeekDay(from systemDayNumber: Int) -> WeekDay? {
        switch systemDayNumber {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return nil
        }
    }
    
    func didTapConnectionButton(in cell: TrackerCollectionViewCell) {
        if Calendar.current.compare(currentDate, to: Date(), toGranularity: .day) == .orderedDescending {
            return
        }
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        trackerCompletion(id: tracker.id)
    }
    
    private func reloadPlaceholder(hasTrackersOnSelectedDate: Bool) {
        if !visibleCategories.isEmpty {
            emptyLogoTextStackView.isHidden = true
            return
        }
        emptyLogoTextStackView.isHidden = false
        
        if hasTrackersOnSelectedDate {
            trackersEmptyLogo.image = UIImage(resource: .nothingFound)
            titleForTrackersEmptyLogo.text = "Ничего не найдено"
        } else {
            trackersEmptyLogo.image = UIImage(resource: .trackersEmptyLogo)
            titleForTrackersEmptyLogo.text = "Что будем отслеживать?"
        }
    }
    
    func createNewHabitVC() {
        if let presented = presentedViewController {
            presented.dismiss(animated: true) { [weak self] in
                self?.presentNewHabit()
            }
        } else {
            presentNewHabit()
        }
    }
    
    private func presentNewHabit() {
        let vc = NewHabitViewController()
        vc.delegate = self
        present(vc, animated: true)
    }
    
    private func deleteTracker(_ tracker: Tracker) {
        do {
            try trackerStore.deleteTracker(with: tracker.id)
            try trackerRecordStore.deleteRecords(for: tracker.id)
            filterTrackersByDate()
        } catch {
            print("Ошибка при удалении трекера: \(error)")
        }
    }
    
    private func editTracker(_ tracker: Tracker) {
        let categoryTitle = categories.first { category in
            category.trackers.contains { $0.id == tracker.id }
        }?.title
        
        let completedCount = completedTrackers.filter { $0.trackerId == tracker.id }.count
        
        let editVC = EditHabitViewController(
            tracker: tracker,
            categoryTitle: categoryTitle,
            completedDaysCount: completedCount
        )
        editVC.delegate = self
        
        present(editVC, animated: true)
    }
    
    private func showDeleteConfirmation(for tracker: Tracker) {
        let alert = UIAlertController(
            title: nil, message: "Уверены ли вы, что хотите удалить трекер?", preferredStyle: .actionSheet
        )
        let delete = UIAlertAction(title: "Удалить", style: .destructive) { [weak self] _ in
            self?.deleteTracker(tracker)
        }
        let cancel = UIAlertAction(title: "Отменить", style: .cancel)
        
        alert.addAction(delete)
        alert.addAction(cancel)
        present(alert, animated: true)
    }
    
    // MARK: - Actions
    
    @objc private func plusButtonTapped() {
        AnalyticsService.shared.report(event: .click, screen: .main, item: .addTrack)
        createNewHabitVC()
    }
    
    @objc private func dateChanged(_ sender: UIDatePicker) {
        self.currentDate = sender.date
        filterTrackersByDate()
    }
    
    @objc private func filterButtonTapped() {
        AnalyticsService.shared.report(event: .click, screen: .main, item: .filter)
        let filtersVC = FiltersViewController()
        filtersVC.delegate = self
        filtersVC.selectedFilter = currentFilter // Передаем текущий фильтр
        present(filtersVC, animated: true)
    }
}

// MARK: - UICollectionViewDeleagateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let availableWidth = collectionView.frame.width - 16 - 16 - 9
        let cellWidth = availableWidth / 2
        
        return CGSize(width: cellWidth, height: 148)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        let isLastSection = section == visibleCategories.count - 1
        return UIEdgeInsets(top: 0, left: 16, bottom: isLastSection ? 80 : 16, right: 16)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        let topPadding: CGFloat = section == 0 ? 34 : 24
        let labelHeight: CGFloat = 23
        let bottomPadding: CGFloat = 12
        return CGSize(
            width: collectionView.bounds.width,
            height: topPadding + labelHeight + bottomPadding
        )
    }
}

// MARK: - UICollectionViewDataSource

extension TrackersViewController: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return visibleCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return visibleCategories[section].trackers.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TrackerCell", for: indexPath) as? TrackerCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        cell.delegate = self
        
        let dateWithoutTime = Calendar.current.startOfDay(for: currentDate)
        let isCompleted = completedTrackers.contains(where: {
            $0.trackerId == tracker.id && Calendar.current.isDate($0.date, inSameDayAs: dateWithoutTime)
        })
        let completedDaysCount = completedTrackers.filter { $0.trackerId == tracker.id }.count
        
        let isTodayOrPast = Calendar.current.compare(currentDate, to: Date(), toGranularity: .day) != .orderedDescending
        
        cell.configure(with: tracker, isCompleted: isCompleted, completedDaysCount: completedDaysCount, isEnabled: isTodayOrPast)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: TrackerSectionHeaderView.reuseIdentifier,
                for: indexPath
              ) as? TrackerSectionHeaderView else {
            return UICollectionReusableView()
        }
        
        header.configure(
            title: visibleCategories[indexPath.section].title,
            topPadding: indexPath.section == 0 ? 34 : 24
        )
        return header
    }
    
}

// MARK: - NewHabitViewControllerDelegate

extension TrackersViewController: NewHabitViewControllerDelegate {
    func didCreateTracker(_ tracker: Tracker, toCategory title: String) {
        
        addTracker(tracker, titleOfCategory: title)
        filterTrackersByDate()
    }
}

// MARK: - Store Delegates

extension TrackersViewController: TrackerCategoryStoreDelegate {
    func categoryStoreDidUpdate() {
        categories = trackerCategoryStore.categories
        filterTrackersByDate()
    }
}

extension TrackersViewController: TrackerStoreDelegate {
    func trackerStoreDidUpdate() {
        categories = trackerCategoryStore.categories
        filterTrackersByDate()
    }
    
}

extension TrackersViewController: TrackerRecordStoreDelegate {
    func didUpdateRecords() {
        completedTrackers = Set((try? trackerRecordStore.fetchRecords()) ?? [])
        filterTrackersByDate()
    }
}

// MARK: - Search Controller Delegate

extension TrackersViewController: UISearchResultsUpdating {
    
    func updateSearchResults(for searchController: UISearchController) {
        filterTrackersByDate()
    }
}

// MARK: - UICollectionViewDelegate

extension TrackersViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        
        return UIContextMenuConfiguration(identifier: indexPath as NSCopying,
                                          previewProvider: nil) { [ weak self ] _ in
            guard let self else { return nil }
            
            let editText = NSLocalizedString("contextMenu.edit", comment: "")
            let deleteText = NSLocalizedString("contextMenu.delete", comment: "")
            
            let editAction = UIAction(title: editText) { _ in
                AnalyticsService.shared.report(event: .click, screen: .main, item: .edit)
                self.editTracker(tracker)
            }
            
            let deleteAction = UIAction(title: deleteText, attributes: .destructive) { _ in
                AnalyticsService.shared.report(event: .click, screen: .main, item: .delete)
                self.showDeleteConfirmation(for: tracker)
            }
            
            return UIMenu(children: [editAction, deleteAction])
        }
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        previewForHighlightingContextMenuWithConfiguration configuration: UIContextMenuConfiguration
    ) -> UITargetedPreview? {
        return makeTargetedPreview(for: configuration)
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        previewForDismissingContextMenuWithConfiguration configuration: UIContextMenuConfiguration
    ) -> UITargetedPreview? {
        return makeTargetedPreview(for: configuration)
    }
    
    private func makeTargetedPreview(for configuration: UIContextMenuConfiguration) -> UITargetedPreview? {
        guard let indexPath = configuration.identifier as? IndexPath,
              let cell = collectionView.cellForItem(at: indexPath) as? TrackerCollectionViewCell else {
            return nil
        }
        
        let parameters = UIPreviewParameters()
        parameters.backgroundColor = .clear
        
        return UITargetedPreview(view: cell.cardView, parameters: parameters)
    }
    
}

extension TrackersViewController: EditHabitViewControllerDelegate {
    func didUpdateTracker(_ tracker: Tracker, toCategory categoryTitle: String) {
        updateTracker(tracker, titleOfCategory: categoryTitle)
        filterTrackersByDate()
    }
}

extension TrackersViewController: FiltersViewControllerDelegate {
    func didSelectFilter(_ filter: TrackerFilter) {
        print("2. Получили фильтр на главном экране: \(filter)")
        if filter == .today {
            currentFilter = .all
            currentDate = Date()
            datePicker.date = currentDate
        } else {
            currentFilter = filter
        }
        
        let titleColor: UIColor = currentFilter.isActive ? .systemRed : .white
        if var config = filtersButton.configuration {
            config.baseForegroundColor = titleColor
            filtersButton.configuration = config
        } else {
            filtersButton.setTitleColor(titleColor, for: .normal)
        }
        
        filterTrackersByDate()
    }
}
