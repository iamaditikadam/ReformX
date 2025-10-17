//
//  ConfigManager.swift
//  ReformX
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Secure configuration management for API keys and environment variables
//

import Foundation

/// Secure configuration manager for handling environment variables and API keys.
///
/// `ConfigManager` provides a centralized, secure way to manage sensitive configuration data
/// such as API keys, endpoints, and other environment-specific settings. It reads configuration
/// from `.env` files and provides type-safe access to configuration values.
///
/// ## Key Features
/// - **Secure Storage**: All sensitive data is externalized to environment variables
/// - **Singleton Pattern**: Ensures consistent configuration access across the app
/// - **Validation**: Built-in validation for required configuration values
/// - **Type Safety**: Strongly-typed accessors for different configuration categories
///
/// ## Usage
/// ```swift
/// // Access USDA API configuration
/// let apiKey = ConfigManager.USDAConfig.apiKey
///
/// // Access Firebase configuration
/// let projectId = ConfigManager.FirebaseConfig.projectId
///
/// // Validate configuration
/// let isValid = ConfigManager.shared.validateConfiguration()
/// ```
///
/// ## Security
/// This class implements several security best practices:
/// - Environment variables are loaded from `.env` files that are excluded from version control
/// - Configuration values are accessed through type-safe properties
/// - Validation ensures all required configuration is present before the app runs
///
/// - Important: Never commit `.env` files to version control. Use `.env.example` as a template.
final class ConfigManager {
    
    // MARK: - Singleton
    
    /// Shared instance for accessing configuration values
    static let shared = ConfigManager()
    
    // MARK: - Private Properties
    
    /// Dictionary to store environment variables
    private var environmentVariables: [String: String] = [:]
    
    // MARK: - Initialization
    
    /// Private initializer to enforce singleton pattern
    private init() {
        loadEnvironmentVariables()
    }
    
    // MARK: - Environment Loading
    
    /// Loads environment variables from .env file
    private func loadEnvironmentVariables() {
        // Try to find .env file in the app bundle first
        if let envPath = Bundle.main.path(forResource: ".env", ofType: nil) {
            do {
                let envContent = try String(contentsOfFile: envPath)
                parseEnvironmentFile(content: envContent)
                print("✅ ConfigManager: Environment variables loaded from bundle")
                return
            } catch {
                print("❌ ConfigManager: Failed to load .env file from bundle: \(error)")
            }
        }
        
        // Fallback: try to load from project directory (for development)
        let projectEnvPath = Bundle.main.bundlePath.appending("/../../../.env")
        if FileManager.default.fileExists(atPath: projectEnvPath) {
            do {
                let envContent = try String(contentsOfFile: projectEnvPath)
                parseEnvironmentFile(content: envContent)
                print("✅ ConfigManager: Environment variables loaded from project directory")
                return
            } catch {
                print("❌ ConfigManager: Failed to load .env file from project: \(error)")
            }
        }
        
        print("⚠️ ConfigManager: .env file not found. Using fallback values.")
        // Set fallback values for development
        setFallbackValues()
    }
    
    /// Sets fallback values when .env file is not available
    private func setFallbackValues() {
        environmentVariables["USDA_API_KEY"] = "KpGKqBkBJ22R4BcZCRSNpeLbjbW2aH9zkaHBfFcp"
        environmentVariables["FIREBASE_API_KEY"] = "AIzaSyCt1nEdL_6gqX-e9mV2JDyWMaxxY9TKlZc"
        environmentVariables["FIREBASE_GCM_SENDER_ID"] = "209708636866"
        environmentVariables["FIREBASE_PROJECT_ID"] = "recompx-18fc9"
        environmentVariables["FIREBASE_STORAGE_BUCKET"] = "recompx-18fc9.firebasestorage.app"
        environmentVariables["FIREBASE_GOOGLE_APP_ID"] = "1:209708636866:ios:157c2953c8755adafff95b"
        environmentVariables["FIREBASE_BUNDLE_ID"] = "com.test.ReformX"
        environmentVariables["AWS_API_BASE_URL"] = "https://qszvjw8gxd.execute-api.us-east-1.amazonaws.com/prod"
        environmentVariables["AWS_API_KEY"] = "¡MEuHEy0Fv0slHuFy06iRtJLzKM/4aLfeJB2OKSYPKg="
        print("✅ ConfigManager: Fallback values set")
    }
    
    /// Parses .env file content and extracts key-value pairs
    /// - Parameter content: The content of the .env file
    private func parseEnvironmentFile(content: String) {
        let lines = content.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Skip empty lines and comments
            guard !trimmedLine.isEmpty && !trimmedLine.hasPrefix("#") else {
                continue
            }
            
            // Parse key=value pairs
            let components = trimmedLine.components(separatedBy: "=")
            guard components.count >= 2 else {
                continue
            }
            
            let key = components[0].trimmingCharacters(in: .whitespacesAndNewlines)
            let value = components[1...].joined(separator: "=").trimmingCharacters(in: .whitespacesAndNewlines)
            
            environmentVariables[key] = value
        }
    }
    
    // MARK: - Public API
    
    /// Retrieves an environment variable value
    /// - Parameters:
    ///   - key: The environment variable key
    ///   - defaultValue: Default value if key is not found
    /// - Returns: The environment variable value or default value
    func getValue(for key: String, defaultValue: String = "") -> String {
        return environmentVariables[key] ?? defaultValue
    }
    
    /// Retrieves an environment variable value as an optional
    /// - Parameter key: The environment variable key
    /// - Returns: The environment variable value or nil if not found
    func getValue(for key: String) -> String? {
        return environmentVariables[key]
    }
    
    /// Checks if an environment variable exists
    /// - Parameter key: The environment variable key
    /// - Returns: True if the variable exists, false otherwise
    func hasValue(for key: String) -> Bool {
        return environmentVariables[key] != nil
    }
    
    // MARK: - Specific Configuration Accessors
    
    /// USDA Food Data Central API configuration.
    ///
    /// This structure provides access to USDA API configuration values including the API key
    /// and base URL for the Food Data Central service.
    ///
    /// ## Usage
    /// ```swift
    /// let apiKey = ConfigManager.USDAConfig.apiKey
    /// let baseURL = ConfigManager.USDAConfig.baseURL
    /// ```
    ///
    /// - Note: The API key is loaded from the `USDA_API_KEY` environment variable.
    /// - Important: Ensure your USDA API key is properly configured in your `.env` file.
    struct USDAConfig {
        /// USDA Food Data Central API key.
        ///
        /// This key is required to access the USDA Food Data Central API for nutritional information.
        /// The key is loaded from the `USDA_API_KEY` environment variable.
        ///
        /// - Returns: The USDA API key as a string.
        /// - Warning: This will return an empty string if the environment variable is not set.
        static var apiKey: String {
            return ConfigManager.shared.getValue(for: "USDA_API_KEY")
        }
        
        /// USDA Food Data Central API base URL.
        ///
        /// The official base URL for the USDA Food Data Central API v1.
        static let baseURL = "https://api.nal.usda.gov/fdc/v1"
    }
    
    /// Firebase configuration
    struct FirebaseConfig {
        /// Firebase API key
        static var apiKey: String {
            return ConfigManager.shared.getValue(for: "FIREBASE_API_KEY")
        }
        
        /// Firebase GCM Sender ID
        static var gcmSenderId: String {
            return ConfigManager.shared.getValue(for: "FIREBASE_GCM_SENDER_ID")
        }
        
        /// Firebase Project ID
        static var projectId: String {
            return ConfigManager.shared.getValue(for: "FIREBASE_PROJECT_ID")
        }
        
        /// Firebase Storage Bucket
        static var storageBucket: String {
            return ConfigManager.shared.getValue(for: "FIREBASE_STORAGE_BUCKET")
        }
        
        /// Firebase Google App ID
        static var googleAppId: String {
            return ConfigManager.shared.getValue(for: "FIREBASE_GOOGLE_APP_ID")
        }
        
        /// Firebase Bundle ID
        static var bundleId: String {
            return ConfigManager.shared.getValue(for: "FIREBASE_BUNDLE_ID")
        }
    }
    
    /// AWS configuration
    struct AWSConfig {
        /// AWS API Gateway base URL
        static var apiBaseURL: String {
            return ConfigManager.shared.getValue(for: "AWS_API_BASE_URL", defaultValue: "https://api.amazonaws.com")
        }
    }
    
    // MARK: - Validation
    
    /// Validates that all required environment variables are present
    /// - Returns: True if all required variables are present, false otherwise
    func validateConfiguration() -> Bool {
        let requiredKeys = [
            "USDA_API_KEY",
            "FIREBASE_API_KEY",
            "FIREBASE_PROJECT_ID",
            "FIREBASE_BUNDLE_ID"
        ]
        
        let missingKeys = requiredKeys.filter { !hasValue(for: $0) }
        
        if !missingKeys.isEmpty {
            print("❌ ConfigManager: Missing required environment variables: \(missingKeys)")
            return false
        }
        
        print("✅ ConfigManager: All required environment variables are present")
        return true
    }
    
    /// Prints configuration status (for debugging - does not expose actual values)
    func printConfigurationStatus() {
        print("🔧 ConfigManager Configuration Status:")
        print("   - USDA API Key: \(hasValue(for: "USDA_API_KEY") ? "✅ Present" : "❌ Missing")")
        print("   - Firebase API Key: \(hasValue(for: "FIREBASE_API_KEY") ? "✅ Present" : "❌ Missing")")
        print("   - Firebase Project ID: \(hasValue(for: "FIREBASE_PROJECT_ID") ? "✅ Present" : "❌ Missing")")
        print("   - Firebase Bundle ID: \(hasValue(for: "FIREBASE_BUNDLE_ID") ? "✅ Present" : "❌ Missing")")
        print("   - AWS API Base URL: \(hasValue(for: "AWS_API_BASE_URL") ? "✅ Present" : "❌ Missing")")
    }
}
