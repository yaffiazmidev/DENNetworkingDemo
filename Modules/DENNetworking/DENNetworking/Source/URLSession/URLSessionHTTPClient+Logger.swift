import Foundation

extension URLSessionHTTPClient {
    func logRequest(_ request: URLRequest, data: Data, httpResponse: HTTPURLResponse) {
        #if DEBUG
        let statusCode = httpResponse.statusCode
        let isSuccess = (200...299).contains(statusCode)

        // Status icons and colors
        let statusIcon = isSuccess ? "✅" : "❌"
        let methodIcon = httpMethodIcon(request.httpMethod)

        // Build log output
        var logOutput = "\n"
        logOutput += "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
        logOutput += "  \(statusIcon) \(methodIcon) \(request.httpMethod ?? "GET") • Status: \(statusCode) • \(httpStatusMessage(statusCode))\n"

        // URL Section
        logOutput += "  🌐 URL\n"
        logOutput += "     \(request.url?.absoluteString ?? "N/A")\n"
        logOutput += "\n"

        // Path Section
        if let path = request.url?.path, !path.isEmpty {
            logOutput += "  📍 PATH\n"
            logOutput += "     \(path)\n"
            logOutput += "\n"
        }

        // Query Parameters Section
        if let query = request.url?.query, !query.isEmpty {
            logOutput += "  🔍 QUERY PARAMETERS\n"
            let params = query.split(separator: "&")
            for param in params {
                let keyValue = param.split(separator: "=", maxSplits: 1)
                if keyValue.count == 2 {
                    let key = keyValue[0].removingPercentEncoding ?? String(keyValue[0])
                    let value = keyValue[1].removingPercentEncoding ?? String(keyValue[1])
                    logOutput += "     • \(key): \(value)\n"
                }
            }
            logOutput += "\n"
        }

        // Headers Section
        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            logOutput += "  📋 HEADERS\n"
            for (key, value) in headers.sorted(by: { $0.key < $1.key }) {
                logOutput += "     • \(key): \(value)\n"
            }
            logOutput += "\n"
        }

        // Request Body Section
        if let body = request.httpBody, !body.isEmpty {
            logOutput += "  📤 REQUEST BODY\n"
            let bodyString = body.toJSONString()
            if !bodyString.isEmpty && bodyString != "null" {
                let bodyLines = bodyString.split(separator: "\n", omittingEmptySubsequences: false)
                for line in bodyLines {
                    logOutput += "     \(line)\n"
                }
            }
            logOutput += "\n"
        }

        // Response Section
        logOutput += "  📥 RESPONSE • \(formatBytes(data.count))\n"

        let responseString = data.toJSONString()
        let lines = responseString.split(separator: "\n", omittingEmptySubsequences: false)
        let maxLines = 50
        let truncated = lines.count > maxLines

        for (index, line) in lines.prefix(maxLines).enumerated() {
            if index < maxLines {
                logOutput += "     \(line)\n"
            }
        }

        if truncated {
            logOutput += "     ... (\(lines.count - maxLines) more lines truncated)\n"
        }

        // cURL Section
        logOutput += "\n"
        logOutput += "  🔧 cURL\n"
        logOutput += "     \(request.toCURL())\n"

        // Footer
        logOutput += "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"

        print(logOutput)
        #endif
    }

    private func httpMethodIcon(_ method: String?) -> String {
        switch method?.uppercased() {
        case "GET": return "📥"
        case "POST": return "📤"
        case "PUT": return "📝"
        case "PATCH": return "🔧"
        case "DELETE": return "🗑️"
        default: return "📡"
        }
    }

    private func httpStatusMessage(_ code: Int) -> String {
        switch code {
        case 200: return "OK"
        case 201: return "Created"
        case 204: return "No Content"
        case 400: return "Bad Request"
        case 401: return "Unauthorized"
        case 403: return "Forbidden"
        case 404: return "Not Found"
        case 405: return "Method Not Allowed"
        case 408: return "Request Timeout"
        case 422: return "Unprocessable Entity"
        case 429: return "Too Many Requests"
        case 500: return "Internal Server Error"
        case 502: return "Bad Gateway"
        case 503: return "Service Unavailable"
        case 504: return "Gateway Timeout"
        default: return "HTTP \(code)"
        }
    }

    private func formatBytes(_ bytes: Int) -> String {
        if bytes < 1024 {
            return "\(bytes) B"
        } else if bytes < 1024 * 1024 {
            return String(format: "%.2f KB", Double(bytes) / 1024.0)
        } else {
            return String(format: "%.2f MB", Double(bytes) / (1024.0 * 1024.0))
        }
    }
}
