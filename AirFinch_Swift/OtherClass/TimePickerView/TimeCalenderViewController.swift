
import UIKit

protocol TimeDelegate {
    func updateSelectedTime(startTime: Int, endTime: Int)
}

class TimeCalenderViewController: UIViewController {
    
    @IBOutlet weak var endTimeButton: UIButton!
    @IBOutlet weak var startTimeButton: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeightConst: NSLayoutConstraint!
    
    @IBOutlet weak var availableView: UIView!
    @IBOutlet weak var availableLabel: UILabel!
    
    @IBOutlet weak var checkInOutView: UIView!
    @IBOutlet weak var checkinOutLabel: UILabel!
    
    @IBOutlet weak var selectionView: UIView!
    @IBOutlet weak var selectionLabel: UILabel!
    
    @IBOutlet weak var selectedView: UIView!
    @IBOutlet weak var selectedLabel: UILabel!
    @IBOutlet weak var chooseButton: UIButton!
    var startIndex: Int!
    var endIndex: Int!
    var delegate: TimeDelegate?
    var timeArr = [Availability]()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)

        self.configUI()
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
            else {}
        }
    }
    func configUI() {
        self.availableView.layer.cornerRadius = 2
        self.checkInOutView.layer.cornerRadius = 2
        self.selectionView.layer.cornerRadius = 2
        self.selectedView.layer.cornerRadius = 2

        self.availableView.setViewMinBorder(color: UIColor(named: "secondary_text") ?? .white)
        self.checkInOutView.setViewMinBorder(color: UIColor(named: "accent") ?? .white)
        self.selectionView.backgroundColor = UIColor(named: "accent") ?? .white
        self.selectedView.backgroundColor = UIColor(named: "secondary_text") ?? .white


        self.availableLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .left, text: "available_time")
        self.checkinOutLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .left, text: "check_in_out_time")
        self.selectionLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .left, text: "current_selection")
        self.selectedLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .left, text: "selected_time")
        
        self.startTimeButton.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, title: "start_time")
        self.endTimeButton.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, title: "end_time")
        self.collectionView.register(UINib(nibName: "DateCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "DateCollectionViewCell")
        
        self.chooseButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.chooseButton.config(color: UIColor(named: "white") ?? .white, font: regularFont, align: .center, title: "choose")
    }
    
    @IBAction func chooseButtonAct(_ sender: UIButton) {
        if let start = self.startIndex, let end = self.endIndex {
            
            self.delegate?.updateSelectedTime(startTime: start, endTime: end)
        }
        self.navigationController?.popViewController(animated: true)
    }
    
}
extension TimeCalenderViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 24
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {

        return CGSize(width: (self.collectionView.frame.width - 30) / 6, height: (self.collectionView.frame.width) / 5)
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DateCollectionViewCell", for: indexPath) as! DateCollectionViewCell

        cell.dateLabel.font = fontRegular13
        cell.dateLabel.numberOfLines = 0
        var time = 0
        if indexPath.item == 0 {
            cell.dateLabel.text = "12\nAM"
            time = 12
        }
        else if indexPath.item < 12 {
            cell.dateLabel.text = "\(indexPath.item)\nAM"
            time = indexPath.item
        }
        else {
            if (indexPath.item - 12) == 0 {
                cell.dateLabel.text = "12\nPM"
                time = 24
            }
            else {
               cell.dateLabel.text = "\(indexPath.item - 12)\nPM"
                time = indexPath.item
            }
        }
        if loadAlreadySelected(index: indexPath.row) {
            cell.type.insert(.AlreadySelected)
        }
        else {
            cell.type.remove(.AlreadySelected)
        }
        if self.startIndex == indexPath.item {
            cell.type.insert(.Selected)
        }
        else if self.endIndex == indexPath.item {
            cell.type.insert(.Selected)
        }
        else if isInBetween(indexPath: indexPath)
        {
            cell.type.insert(.Selected)
        }
        else {
            cell.type.remove(.Selected)
        }
        cell.configTimeCell()
        return cell
        
    }
    func loadAlreadySelected(index: Int) -> Bool {

        for time in self.timeArr {
            var start = 0
            if time.startdate < 12 {
                start = time.startdate
            }
            else {
                start = time.startdate
            }
            var end = 0
            if time.enddate < 12 {
                end = time.enddate
            }
            else {
                end = time.enddate
            }
            print("helllo \(start) \(end) \(index)")
            if index == start || index == end || (index > start && index < end) {
                return true
            }
        }
        return false
    }
    func checkInetweenCells(index: Int) -> Bool {
        for time in self.timeArr {
            if (index > time.startdate && index < time.enddate) {
                return true
            }
        }
        return false
    }
    func ifAlreadySelected(index: Int) -> Bool {
        if startIndex != nil {
            for time in self.timeArr {
                var start = 0
                if time.startdate == 12 {
                    start = 0
                }
                else if time.startdate < 12 {
                    start = time.startdate
                }
                else {
                    if time.startdate == 24 {
                        start = 12
                    }
                    else {
                        start = time.startdate
                    }
                }
                var end = 0
                if time.enddate == 12 {
                    end = 0
                }
                else if time.enddate < 12 {
                    end = time.enddate
                }
                else {
                    if time.enddate == 24 {
                        end = 12
                    }
                    else {
                        end = time.enddate
                    }
                }
                if (startIndex <= start && index >= end) {
                    return false
                }
            }
        }
        
        return true
    }
    func isInBetween(indexPath: IndexPath) -> Bool {
        if let start = startIndex, let end = endIndex {
            return ((indexPath.item > start) && (indexPath.item < end))
        }
        return false
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if !self.checkInetweenCells(index: indexPath.item) {
            if self.startIndex == nil {
                self.startIndex = indexPath.item
            }
            else {
                if self.endIndex == nil && indexPath.item > self.startIndex {
                    
                    if ifAlreadySelected(index: indexPath.item) {
                        self.endIndex = indexPath.item
                    }
                    else {
                        self.startIndex = nil
                    }
                }
                else {
                    self.startIndex = indexPath.item
                    self.endIndex = nil
                }
            }
            self.updateStartEndTime()
            self.collectionView.reloadData()
        }
        
    }
    
    func updateStartEndTime() {
        if let start = self.startIndex {
            if start == 0 {
                self.startTimeButton.setTitle("12 AM", for: .normal)
            }
            else if start < 12 {
                self.startTimeButton.setTitle("\(start) AM", for: .normal)
            }
            else {
                if start - 12 == 0 {
                    self.startTimeButton.setTitle("12 PM", for: .normal)
                }
                else {
                    self.startTimeButton.setTitle("\(start - 12) PM", for: .normal)
                }
            }
        }
        if let end = self.endIndex {
            if end == 0 {
                self.endTimeButton.setTitle("12 AM", for: .normal)
            }
            else if end < 12 {
                self.endTimeButton.setTitle("\(end) AM", for: .normal)
            }
            else {
                if end - 12 == 0 {
                    self.endTimeButton.setTitle("12 PM", for: .normal)
                }
                else {
                    self.endTimeButton.setTitle("\(end - 12) PM", for: .normal)
                }
            }
        }
    }
    
}
