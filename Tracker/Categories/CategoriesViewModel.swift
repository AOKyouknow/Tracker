//
//  CategoriesViewModel.swift
//  Tracker
//
//  Created by Алик on 30.11.2026.
//

import Foundation

struct CategoryCellViewModel {
    let title: String
    let isSelected: Bool
    let isFirst: Bool
    let isLast: Bool
}

final class CategoriesViewModel {
    
    // MARK: - Bindings
    
    var onCategoriesUpdated: (() -> Void)?
    var onCategorySelected: ((String) -> Void)?
    
    
    // MARK: - Properties
    private let categoryStore: TrackerCategoryStore
    
    private var categories: [TrackerCategory] = [] {
        didSet {
            onCategoriesUpdated?()
        }
    }
    
    private var selectedCategoryTitle: String?
    
    
    // MARK: - Init
    init(
        categoryStore: TrackerCategoryStore = TrackerCategoryStore(),
        selectedCategoryTitle: String? = nil
    ) {
        self.categoryStore = categoryStore
        self.selectedCategoryTitle = selectedCategoryTitle
        
        self.categoryStore.delegate = self
    }
    
    // MARK: - Public Methods
    
    func loadCategories() {
        categories = categoryStore.categories
    }
    
    func addCategory(title: String) {
        do {
            try categoryStore.addNewCategory(title: title)
        } catch {
            print("Ошибка сохранения категории в Core Data \(error)")
        }
    }
    
    func selectCategory(at index: Int) {
        guard index < categories.count else { return }
        
        let title = categories[index].title
        selectedCategoryTitle = title
        onCategoriesUpdated?()
        onCategorySelected?(title)
    }
    
    func cellViewModel(at index: Int) -> CategoryCellViewModel? {
        guard index < categories.count else { return nil }
        
        let title = categories[index].title
        let isSelected = (title == selectedCategoryTitle)
        let isFirst = (index == 0)
        let isLast = (index == categories.count - 1)
        
        return CategoryCellViewModel(
            title: title,
            isSelected: isSelected,
            isFirst: isFirst,
            isLast: isLast
        )
    }
    
    var numberOfCategories: Int {
        categories.count
    }
    
    var isCategoriesEmpty: Bool {
        categories.isEmpty
    }
}

// MARK: - TrackerCategoryStoreDelegate

extension CategoriesViewModel: TrackerCategoryStoreDelegate {
    func categoryStoreDidUpdate() {
        categories = categoryStore.categories
    }
}
