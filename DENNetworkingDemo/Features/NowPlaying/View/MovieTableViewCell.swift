//
//  MovieTableViewCell.swift
//  DENNetworkingDemo
//
//  Created by DENAZMI on 25/11/25.
//

import UIKit

// MARK: - Movie Table View Cell
class MovieTableViewCell: UITableViewCell {
    static let identifier = "MovieTableViewCell"

    private let titleLabel = UILabel()
    private let releaseDateLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureUI() {
        accessoryType = .disclosureIndicator

        // Configure title label
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        titleLabel.numberOfLines = 2

        // Configure release date label
        releaseDateLabel.font = UIFont.systemFont(ofSize: 14)
        releaseDateLabel.textColor = .secondaryLabel

        // Add subviews
        contentView.addSubview(titleLabel)
        contentView.addSubview(releaseDateLabel)

        // Setup constraints
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        releaseDateLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            // Title label
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            // Release date label
            releaseDateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            releaseDateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            releaseDateLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            releaseDateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }

    func configure(with movie: NowPlaying.FetchMovies.ViewModel.MovieViewModel) {
        titleLabel.text = movie.title
        releaseDateLabel.text = movie.releaseDate
    }
}
