# Final Architecture: Simple Web Server

The application will consist of two primary files within the `repo/` directory.

1.  **`package.json`**:
    -   Defines the Node.js project.
    -   Lists `express` as a dependency.
    -   Includes a `start` script to run the application.

2.  **`index.js`**:
    -   The main application entry point.
    -   Imports the `express` library.
    -   Creates an Express application.
    -   Defines the GET `/` route to return the required JSON response.
    -   Starts the server on port 3000.
