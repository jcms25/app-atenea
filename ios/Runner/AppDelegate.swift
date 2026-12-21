import UIKit
import Flutter
import Firebase
import TPVVInLibrary


@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  
    var flutterResult : FlutterResult?
    
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // Configure Firebase
    FirebaseApp.configure()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // UIScene: los plugins y los canales se registran cuando Flutter crea su motor implícito
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // Register Flutter plugins
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Set up the MethodChannel for native sorting
    let messenger = engineBridge.applicationRegistrar.messenger()
    let sortingChannel = FlutterMethodChannel(name: "native_sorting", binaryMessenger: messenger)
    let channel = FlutterMethodChannel(name: "com.example.payment", binaryMessenger: messenger)
    
      //sorting according to spanish character
      sortingChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
        if call.method == "sortSpanish" {
            guard let args = call.arguments as? [String: Any],
                  let items = args["items"] as? [[String: Any]],
                  let key = args["key"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Items or key is missing", details: nil))
                return
            }
            let sortedItems = self.sortObjectsByKey(items: items, key: key)
            result(sortedItems)
        } else {
            result(FlutterMethodNotImplemented)
        }
    }
      
      //starting redsys payment
      channel.setMethodCallHandler { call, result in
          if call.method == "startRedsysPayment" {
              
              self.flutterResult = result
              
              guard let args = call.arguments as? [String: Any],
                    let orderId = args["orderId"] as? String,
                    let amount = args["amount"] as? Double,
                    let method = args["payment_method"] as? String,
                    let signature = args["signature"] as? String,
                    let merchantParams = args["merchantParams"] as? String else {
                  result(FlutterError(code: "MISSING_ARGUMENT", message: "Required params not passed", details: nil))
                  return
              }

              if let rootVC = UIApplication.shared.windows.first?.rootViewController {
                  self.startRedsysPayment(
                      from: rootVC,
                      flutterResult: result,
                      orderId: orderId,
//                      amount: amount,
                      amount: amount,
                      paymentMethodType: method,
                      signature: signature,
                      merchantParams: merchantParams
                  )
                  print(amount)
                  result(FlutterError(code: "false", message: "Can't get root controller", details: nil))
              } else {
                  print("NO_ROOT_CONTROLLER")
                  result(FlutterError(code: "NO_ROOT_CONTROLLER", message: "Can't get root controller", details: nil))
              }
          } else {
              print("This is executed")
              result(FlutterMethodNotImplemented)
          }
      }
      
  }

  /// Native sorting function using `localizedStandardCompare`
  private func sortObjectsByKey(items: [[String: Any]], key: String) -> [[String: Any]] {
      return items.sorted {
          let value1 = ($0[key] as? String) ?? ""
          let value2 = ($1[key] as? String) ?? ""
          return value1.localizedStandardCompare(value2) == .orderedAscending
      }
  }
    

  private func startRedsysPayment(
        from controller: UIViewController,
        flutterResult: @escaping FlutterResult,
        orderId: String,
        amount: Double,
        paymentMethodType: String,
        signature: String,
        merchantParams: String
    ) {
//        print("🟡 Starting Redsys Payment")
//        print("Order ID: \(orderId)")
//        print("Amount: \(amount)")
//        print("Payment Method: \(paymentMethodType)")
//        print("Signature: \(signature)")
//        print("Merchant Params: \(merchantParams)")

        // ✅ 1. Configure Redsys SDK
        let config = TPVVConfiguration.shared
        config.appEnviroment = .Real  // Use `.production` for live
        config.appFuc = "348775818"
        config.appTerminal = "001"
        config.appCurrency = "978"
        config.appLicense = "Dyxi2F9qUn5wFWN3AkK"  // Only if your version needs it
        config.appMerchantDescription = "Test Payment"
        config.appMerchantConsumerLanguage = "001"
     /*   config.appMerchantPayMethods = "Cz" */ // Accept both Card + Bizum
        
        /*
         
         IOS License Key : SVpKYSNRmlNPHixFOUG9
         
         */
        
        
        // ✅ 2. Build extra parameters (required by Redsys)
        var extraParams: [String: String] = [
            "Ds_SignatureVersion": "HMAC_SHA256_V1",
            "Ds_MerchantParameters": merchantParams,
            "Ds_Signature": signature
        ]

        // ✅ Optional: limit to Bizum
        if paymentMethodType == "Bizum" {
            extraParams["Ds_Merchant_PayMethods"] = "z"
        }

        let webViewPaymentController = WebViewPaymentController(orderNumber: orderId, amount: amount, productDescription: "Order From Mobile App.", transactionType: TransactionType.normal, identifier: "", extraParams: extraParams)
        
        
        webViewPaymentController.delegate = self
        
        controller.present(webViewPaymentController, animated: true, completion: nil)

        
    }
}

extension AppDelegate: WebViewPaymentResponseDelegate {
    func responsePaymentOK(response: WebViewPaymentResponseOK) {
        
        let resultData: [String: Any] = [
             "status": true,
             "order": response.Ds_Order ?? "",
             "amount": response.Ds_Amount ?? "",
             "currency": response.Ds_Currency ?? "",
             "authCode": response.Ds_AuthorisationCode ?? "",
             "date": response.Ds_Date ?? "",
             "time": response.Ds_Hour ?? "",
             "merchantData": response.Ds_MerchantData ?? ""
         ]

        
        flutterResult?(resultData)
        flutterResult = nil
    }

    func responsePaymentKO(response: WebViewPaymentResponseKO) {
        let resultData: [String: Any] = [
                "status": "false",
                "raw" : "\(response)"
            ]

        flutterResult?(resultData)
        flutterResult = nil
    }
}
