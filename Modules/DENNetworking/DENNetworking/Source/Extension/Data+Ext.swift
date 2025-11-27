import Foundation

extension Data {
    func toJSONString() -> String {
        if let jsonObject = try? JSONSerialization.jsonObject(with: self, options: .mutableContainers),
           let jsonDataPretty = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
           let jsonString = String(data: jsonDataPretty, encoding: .utf8) {
            return jsonString  // This will print the formatted JSON in the debug console
        } else {
            print("Failed to format JSON")
            return ""
        }
    }
}
