# Technical Notes

## Choice of Programming Language

The service and development team's primary technology stack is Node.js. However, I chose Python for implementing the API test suite.

The decision was based on the scope of the task, which focuses on HTTP API behavior, authentication, authorization, and response validation rather than Node.js-specific functionality.

Python provides several advantages for this purpose:

- **Simplicity:** Python's standard library provides HTTP request capabilities without requiring an additional HTTP client dependency.
- **Test automation:** Pytest offers a straightforward and readable framework for organizing test cases, assertions, and execution.
- **Maintainability:** The tests are separated from the service implementation and focus on externally observable API behavior.
- **Lightweight setup:** The implementation requires only a small number of external dependencies, currently Pytest and Loguru.

Using Python does not introduce a dependency into the Node.js service itself. The test suite runs independently and communicates with the service through its HTTP API.

I recognize that using Node.js for the test suite could provide consistency with the team's existing stack and simplify shared tooling and maintenance. However, for the current scope, Python provides a lightweight and effective solution without compromising the ability to validate the service's behavior.

## Trade-offs

The main trade-off is the introduction of a second programming language into the team's development workflow. This may require additional familiarity and maintenance if the test suite grows.

For a larger, long-term testing framework maintained by the development team, I would consider aligning the automation stack with Node.js to improve consistency and reduce tooling fragmentation.