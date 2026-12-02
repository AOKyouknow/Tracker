//
//  CategoriesViewModel.swift
//  Tracker
//
//  Created by Алик on 30.11.2026.
//

import Foundation

final class CategoriesViewModel {
    
    //MARK: - Bindings
    
    var onCategoriesUpdated: (() -> Void)?
    var onCategorySelected: ((String) -> Void)?
    
    
    //MARK: - Properties
    private let categoryStore: TrackerCategoryStore
    
    private(set) var categories: [TrackerCategory] = [] {
        didSet {
            onCategoriesUpdated?()
        }
    }
    
    private(set) var selectedCategoryTitle: String?
    
    
        //MARK: - INIT
    init(
        categoryStore: TrackerCategoryStore = TrackerCategoryStore(),
        selectedCategoryTitle: String? = nil
    ) {
        self.categoryStore = categoryStore
        self.selectedCategoryTitle = selectedCategoryTitle
        
        self.categoryStore.delegate = self
    }
    
    //MARK: - Public Methods
    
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
        
       func isCategorySelected(at index: Int) -> Bool {
            guard index < categories.count else { return false }
            return categories[index].title == selectedCategoryTitle
        }
    }

    // MARK: - TrackerCategoryStoreDelegate

    extension CategoriesViewModel: TrackerCategoryStoreDelegate {
       func categoryStoreDidUpdate() {
            categories = categoryStore.categories
        }
    }
    
    

