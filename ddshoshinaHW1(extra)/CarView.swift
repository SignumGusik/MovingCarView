import UIKit


class CarView: UIView {
    private var body: [UIView] = []
    private var isAnimatingLines = true
    private var movingForward = true
    private var rightWheel = UIView()
    private var leftWheel = UIView()
    private var insideRightWheel = UIView()
    private var insideLeftWheel = UIView()
    
    var isDriving = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCar()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCar()
    }

    // конструирование машинки
    private func setupCar() {
        backgroundColor = .clear
        
        // корпус
        let linesCount = 17
        for _ in 0..<linesCount {
            let line = UIView()
            line.backgroundColor = .systemBlue
            line.layer.cornerRadius = 15
            line.layer.shadowColor = UIColor.black.cgColor
            line.layer.shadowOpacity = 0.3
            line.layer.shadowOffset = CGSize(width: 0, height: 2)
            line.layer.shadowRadius = 3
            line.layer.masksToBounds = false
            addSubview(line)
            body.append(line)
        }
        
        // колеса
        leftWheel.backgroundColor = .systemBlue
        addSubview(leftWheel)
        rightWheel.backgroundColor = .systemBlue
        addSubview(rightWheel)
        
        insideLeftWheel.backgroundColor = .white
        insideRightWheel.backgroundColor = .white
        addSubview(insideLeftWheel)
        addSubview(insideRightWheel)
    }

    // параметры(внешний вид) для всех элементов машинки
    override func layoutSubviews() {
        super.layoutSubviews()

        // корпус
        let heights: [Int] = [6, 9, 14, 11, 11, 11, 15, 15, 14, 13, 12, 9, 8, 4, 3, 4, 6] // длины полос
        let y: [Int] = [5, 4, 1, 5, 6, 6, 1, 1, 1, 1, 1, 1, 1, 5, 6, 5, 2] // расположения по у полос
        let scale: CGFloat = 5

        // рисуем линии справа налево (для нормального движения волны)
        for (index, line) in body.enumerated() {
            line.frame = CGRect(
                x: CGFloat(16 - index) * scale * 2,
                y: bounds.height - CGFloat(y[16 - index]) * scale - CGFloat(heights[16 - index]) * scale,
                width: scale,
                height: CGFloat(heights[16 - index]) * scale
            )
            line.backgroundColor = .systemBlue
            line.layer.cornerRadius = scale * 0.3
        }
        
        // колеса
        let wheelRadius: CGFloat = 25
        leftWheel.frame = CGRect(
            x: scale * 2 * 3,
            y: bounds.height - scale - 15,
            width: wheelRadius,
            height: wheelRadius
        )
        leftWheel.layer.cornerRadius = wheelRadius / 2

        rightWheel.frame = CGRect(
            x: scale * 2 * 13,
            y: bounds.height - scale - 15,
            width: wheelRadius,
            height: wheelRadius
        )
        rightWheel.layer.cornerRadius = wheelRadius / 2
        
        // настройка внутренних ромбиков в колесах
        let insideWheelSize = leftWheel.bounds.size.width * 0.6
        
        // левый ромб
        insideLeftWheel.frame = CGRect(
            x: leftWheel.frame.origin.x + (leftWheel.bounds.width - insideWheelSize) / 2,
            y: leftWheel.frame.origin.y + (leftWheel.bounds.height - insideWheelSize) / 2,
            width: insideWheelSize,
            height: insideWheelSize
        )
        insideLeftWheel.backgroundColor = .white
        insideLeftWheel.transform = CGAffineTransform(rotationAngle: .pi / 4)
        insideLeftWheel.layer.cornerRadius = insideWheelSize * 0.2
        
        // правый ромб
        insideRightWheel.frame = CGRect(
            x: rightWheel.frame.origin.x + (rightWheel.bounds.width - insideWheelSize) / 2,
            y: rightWheel.frame.origin.y + (rightWheel.bounds.height - insideWheelSize) / 2,
            width: insideWheelSize,
            height: insideWheelSize
        )
        insideRightWheel.backgroundColor = .white
        insideRightWheel.transform = CGAffineTransform(rotationAngle: .pi / 4)
        insideRightWheel.layer.cornerRadius = insideWheelSize * 0.2 
    }
    
    
    private func stop() {
        isDriving = false
        isAnimatingLines = false
        insideLeftWheel.layer.removeAnimation(forKey: "rotationAnimation")
        insideRightWheel.layer.removeAnimation(forKey: "rotationAnimation")
        layer.removeAllAnimations()
    }

    // функция для вызова движения линий корпуса и колес
    func animateCar() {
        if isDriving{
            stop()
        } else {
            isDriving = true
            isAnimatingLines = true
            shakeLine(at: 0)
            DispatchQueue.main.async { [weak self] in
                self?.drive()
            }
            wheelAction()
        }
    }

    // анимация линий корпуса
    private func shakeLine(at index: Int) {
        guard isAnimatingLines else { return }
        
        // когда полная волна закончилась, то ждем 0.3 и запускаем ее заново
        guard index < body.count else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.shakeLine(at: 0)
            }
            return
        }
        
        let line = body[index]
        
        // поднятие вверх
        UIView.animate(
            withDuration: 0.2,
            delay: 0.05,
            options: [.curveEaseInOut],
            animations: {
                line.frame.origin.y -= 5
            }
        ) { _ in // вниз
            UIView.animate(
                withDuration: 0.2,
                delay: 0,
                options: [.curveEaseInOut],
                animations: {
                    line.frame.origin.y += 5
                }
            )
        }
        
        // запуск след линии
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.shakeLine(at: index + 1)
        }
    }
    
    // анимация ромбов внутри колес
    private func wheelAction(){
        
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.fromValue = 0
        rotation.toValue = CGFloat.pi * 2
        rotation.duration = 2
        rotation.repeatCount = .infinity // бесконечно
        insideLeftWheel.layer.add(rotation, forKey: "rotationAnimation")
        insideRightWheel.layer.add(rotation, forKey: "rotationAnimation")
    }

   
    // движение всего СarView
    func drive() {
        
        guard window != nil else { return }

        let screenWidth = superview?.bounds.width ?? UIScreen.main.bounds.width
        let step: CGFloat = 30
        let delta = movingForward ? step : -step // вперед или назад

        // где окажутся левый и правый края машинки после каждого шага
        let proposedMinX = frame.minX + delta
        let proposedMaxX = frame.maxX + delta

        // движение до правого края
        if movingForward && proposedMinX >= screenWidth {
            movingForward = false
            UIView.animate(withDuration: 0.3, animations: {
                self.transform = CGAffineTransform(scaleX: -1, y: 1) // разворот
            }) { _ in // после разворота снова запускаем движение
                if self.isDriving {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        self.drive()
                    }
                }
            }
            return
        }

        // движение до левого края
        if !movingForward && proposedMaxX <= 0 {
            movingForward = true
            UIView.animate(withDuration: 0.3, animations: {
                self.transform = .identity // обратно разворачиваем
            }) { _ in
                if self.isDriving {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        self.drive()
                    }
                }
            }
            return
        }

        // обычный шаг движения
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveLinear], animations: {
            self.center.x += delta
        }) { _ in
            if self.isDriving { self.drive() }
        }
    }
}
