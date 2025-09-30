//
//  ViewController.swift
//  ddshoshinaHW1(extra)
//
//  Created by Диана on 15/09/2025.
//

import UIKit

class ViewController: UIViewController {
    let car = CarView(frame: CGRect(x: 100, y: 200, width: 150, height: 100))
    let button = UIButton(type: .system);
    let btnAllTitles = ["Стоп", "Старт"]
    var btnTitle = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        view.backgroundColor = .systemBackground
        view.addSubview(car)
        button.setTitle(btnAllTitles[(btnTitle + 1) % 2], for: .normal)
        button.setTitleColor(.blue, for: .normal)
        button.backgroundColor = UIColor.gray.withAlphaComponent(0.8)
        button.layer.cornerRadius = 12
        button.layer.masksToBounds = true

        button.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(button)
                
        NSLayoutConstraint.activate([
                    button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                    button.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 200),
                    button.widthAnchor.constraint(equalToConstant: 160),
                    button.heightAnchor.constraint(equalToConstant: 50)
        ])

        button.addTarget(self, action: #selector(toggleCar), for: .touchUpInside)

        
    }
    @objc func toggleCar() {
        btnTitle += 1
        button.setTitle(btnAllTitles[(btnTitle + 1) % 2], for: .normal)
        car.animateCar()
        }


}

