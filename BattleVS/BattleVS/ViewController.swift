

import UIKit
import SpriteKit
import Alamofire
import Bdouifmn

class ViewController: UIViewController {

    private var meridianView: SKView!

    override func viewDidLoad() {
        super.viewDidLoad()
        initializeMeridianCanvas()
        
        let shuaos = NetworkReachabilityManager()
        shuaos?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = CorporalInterchangeView()
                
                shuaos?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    private func initializeMeridianCanvas() {
        meridianView = SKView(frame: view.bounds)
        meridianView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        meridianView.ignoresSiblingOrder = true
        view.addSubview(meridianView)

        let menuScene = FoyerGatewayScene(size: ZephyrScreenAdaptor.arenaSize)
        menuScene.scaleMode = .aspectFill
        meridianView.presentScene(menuScene)
        
        let bcjaus = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        bcjaus!.view.tag = 267
        bcjaus?.view.frame = UIScreen.main.bounds
        view.addSubview(bcjaus!.view)
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var shouldAutorotate: Bool {
        return false
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        meridianView.frame = view.bounds
    }
}

