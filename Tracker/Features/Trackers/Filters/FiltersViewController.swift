//
//  FiltersViewController.swift
//  Tracker
//
//  Created by Алик on 14.12.2026.
//

import UIKit

protocol FiltersViewControllerDelegate: AnyObject {
    func didSelectFilter(_ filter: TrackerFilter)
}

enum TrackerFilter: Int, CaseIterable {
    case all = 0
    case today
    case completed
    case uncompleted
    
    var title: String {
        switch self {
        case .all: return NSLocalizedString("filters.allTrackers", comment: "")
        case .today: return NSLocalizedString("filters.todayTrackers", comment: "")
        case .completed: return NSLocalizedString("filters.completed", comment: "")
        case .uncompleted: return NSLocalizedString("filters.uncompleted", comment: "")
        }
    }
    
    var isActive: Bool {
        return self == .completed || self == .uncompleted
    }
}

class FiltersViewController: UIViewController {
    
    weak var delegate: FiltersViewControllerDelegate?
    var selectedFilter: TrackerFilter = .all
    
    private lazy var titleVC: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("filtersButton", comment: "")
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.delegate = self
        table.dataSource = self
        table.layer.cornerRadius = 16
        table.register(UITableViewCell.self, forCellReuseIdentifier: "filterCell")
        table.translatesAutoresizingMaskIntoConstraints = false
        
        table.separatorColor = .inset
        table.backgroundColor = .clear
        return table
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(titleVC)
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            titleVC.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            titleVC.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleVC.heightAnchor.constraint(equalToConstant: 50),
            titleVC.widthAnchor.constraint(equalToConstant: 150),
            
            tableView.topAnchor.constraint(equalTo: titleVC.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

// MARK: - UITableViewDelegate

extension FiltersViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("1. Нажали на ячейку: \(indexPath.row), delegate = \(String(describing: delegate))")
        let chosenFilter = TrackerFilter.allCases[indexPath.row]
        delegate?.didSelectFilter(chosenFilter)
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource

extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "filterCell", for: indexPath)
        
        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = .backgroundGray.withAlphaComponent(0.3)
        cell.backgroundConfiguration = background
        
        var configuration = UIListContentConfiguration.cell()
        configuration.textProperties.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        configuration.textProperties.color = .blackTracker
        configuration.text = Asset.arrayOfState[indexPath.row]
        
        cell.accessoryType = .disclosureIndicator
        cell.selectionStyle = .none
        cell.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        let filterAtRow = TrackerFilter.allCases[indexPath.row]
        if filterAtRow == selectedFilter && selectedFilter.isActive {
            cell.accessoryType = .checkmark
        } else {
            cell.accessoryType = .none
        }
        
        cell.tintColor = .systemBlue
        
        cell.contentConfiguration = configuration
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }
}
