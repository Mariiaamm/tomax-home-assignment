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

## AI-Assisted Development

Several AI tools were used throughout the assignment as development and QA assistants:

- **GitHub Copilot CLI (VS Code):** Assisted with code implementation, test generation, and improvements to the test infrastructure.
- **ChatGPT:** Supported requirements analysis, test planning, technical discussions, and independent review of implementation decisions.
- **Claude Chat:** Provided additional analysis and alternative suggestions for evaluating the application, test scenarios, and potential issues.

Rather than relying on a single AI tool, I used a cross-validation approach. Outputs and suggestions from different assistants were compared and reviewed against the actual application implementation and assignment requirements.

The AI tools supported different stages of the workflow, including:

- Reviewing assignment requirements and translating them into testing objectives.
- Understanding the existing application architecture and API endpoints.
- Analyzing the implementation and identifying potential functional and security issues.
- Creating and improving `TEST_PLAN.md`.
- Generating draft pytest test cases based on identified requirements and risks.
- Reviewing the implemented tests and suggesting improvements.
- Supporting the development of test infrastructure and documentation.

AI-generated suggestions were treated as recommendations rather than final decisions. I remained responsible for evaluating the results, selecting appropriate solutions, and validating the final implementation.

## Limitations and Challenges

The generated test code was generally of good quality. However, the initial project did not provide the infrastructure required to run and maintain an automated test suite.

Several important components were missing:

- No established structure for organizing automated tests.
- No logging mechanism for test execution and troubleshooting.
- No `requirements.txt` file defining the test dependencies.
- No documentation explaining how to install dependencies, execute tests, or interpret test results.

These gaps required additional work beyond generating individual test cases. I established the supporting test infrastructure, introduced structured logging, organized the test suite, and prepared the necessary execution documentation with AI assistance.

This highlighted an important limitation of AI-assisted development: generating individual code components does not automatically produce a complete, maintainable, and reproducible testing solution.

## Verification and Quality Control

AI-generated code and recommendations were not accepted without review.

The validation approach focused on checking suggestions against the actual application behavior, assignment requirements, and intended test coverage.

The goal was to ensure that the final test suite reflects real API behavior and that its assertions validate the expected results rather than simply confirming that the generated code executes.

## AI Interaction Evidence

Representative prompts and/or relevant AI session exports are provided as supplementary evidence of the AI-assisted development process.
