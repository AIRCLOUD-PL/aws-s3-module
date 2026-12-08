# Contributing to AWS Modules Validation

## 🤝 Welcome Contributors!

Thank you for your interest in contributing to our enterprise-grade AWS Terraform modules! This guide will help you get started.

## 📋 Prerequisites

- **Terraform**: >= 1.5.0
- **Go**: >= 1.22
- **AWS CLI**: Latest version
- **Git**: Latest version
- **Valid AWS account** with appropriate permissions

## 🏗️ Development Environment Setup

### 1. Clone the Repository
```bash
git clone https://github.com/AIRCLOUD-PL/aws-s3-module.git
cd aws-s3-module
```

### 2. Set Up AWS Credentials
```bash
# Method 1: AWS CLI
aws configure
aws sts get-caller-identity

# Method 2: Environment Variables
export AWS_ACCESS_KEY_ID="your-access-key-id"
export AWS_SECRET_ACCESS_KEY="your-secret-access-key"
export AWS_REGION="eu-west-1"
```

### 3. Test Environment
```bash
# Test a specific module
cd modules/aws-example-module/test
go mod tidy
go test -v -timeout 30m
```

## 📝 Contribution Workflow

### 1. Create Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Follow our coding standards
- Add tests for new functionality
- Update documentation

### 3. Run Tests Locally
```bash
# Test specific module
cd modules/your-module/test
go test -v

# Validate Terraform
cd modules/your-module
terraform init -backend=false
terraform validate
```

### 4. Submit Pull Request
- Fill out PR template completely
- Ensure all checks pass
- Request review from appropriate team

## 🎯 Types of Contributions

### 🐛 Bug Fixes
- Fix security vulnerabilities
- Resolve Terraform validation issues
- Improve test reliability

### ✨ New Features
- Add new AWS modules
- Enhance existing modules
- Improve security compliance

### 📚 Documentation
- Update README files
- Improve code comments
- Add usage examples

### 🧪 Testing
- Add test coverage
- Improve test reliability
- Add security tests

## 📐 Coding Standards

### Terraform Code
```hcl
# Use descriptive resource names
resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name

  # Always include security configurations
  tags = merge(local.default_tags, var.tags)
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

### Go Test Code
```go
func TestAwsModule(t *testing.T) {
    t.Parallel()

    // Setup test configuration
    config := TestConfig{
        Region: os.Getenv("AWS_REGION"),
        // ... other config
    }

    // Skip if credentials not available
    if config.Region == "" {
        t.Skip("Skipping test - AWS credentials not configured")
    }

    // Test implementation
    // ...
}
```

## 🔒 Security Guidelines

### Security Requirements
- ✅ All S3 buckets must block public access by default
- ✅ Enable encryption at rest and in transit
- ✅ Implement IAM and least privilege access
- ✅ Add lifecycle policies and monitoring
- ✅ Follow the AWS Well-Architected Framework / CIS AWS Foundations Benchmark

### Security Testing
- All modules must pass security compliance tests
- Regular vulnerability scanning required
- Security audit before major releases

## 📊 Module Structure

Each module must follow this structure:
```
modules/aws-example-module/
├── main.tf              # Main resources
├── variables.tf         # Input variables
├── outputs.tf          # Output values
├── versions.tf         # Provider versions
├── README.md           # Module documentation
├── SECURITY.md         # Security considerations
├── examples/
│   └── basic-example/  # Usage examples
├── test/
│   ├── go.mod         # Go module definition
│   └── *_test.go      # Terratest files
└── .github/workflows/ # CI/CD pipeline
```

## 🧪 Testing Requirements

### Unit Tests
- Test all module functionality
- Validate security configurations
- Check compliance requirements

### Integration Tests
- Multi-environment testing
- Cross-module compatibility
- End-to-end scenarios

### Security Tests
- IAM validation
- Encryption compliance
- Public-access verification

## 📋 Pull Request Checklist

Before submitting your PR, ensure:

- [ ] **Code Quality**
  - [ ] Terraform code validates successfully
  - [ ] Go code builds without errors
  - [ ] All tests pass locally
  - [ ] Code follows style guidelines

- [ ] **Documentation**
  - [ ] README updated (if applicable)
  - [ ] Code comments added
  - [ ] Examples provided
  - [ ] CHANGELOG updated

- [ ] **Security**
  - [ ] Security review completed
  - [ ] No secrets in code
  - [ ] Compliance requirements met
  - [ ] Security tests added

- [ ] **Testing**
  - [ ] New tests for new functionality
  - [ ] Existing tests still pass
  - [ ] Test coverage maintained
  - [ ] Integration tests updated

## 🎖️ Recognition

Contributors will be recognized in:
- Release notes
- Repository contributors section
- Annual contributor appreciation
- Technical blog posts (with permission)

## 📞 Getting Help

### Communication Channels
- **GitHub Issues**: Bug reports and feature requests
- **GitHub Discussions**: General questions and ideas
- **Slack**: `#aws-modules` channel (internal)
- **Email**: aws-modules@aircloud.pl

### Code Review Process
1. **Automated Checks**: CI/CD pipeline runs automatically
2. **Peer Review**: At least 2 approvals required
3. **Security Review**: Security team review for sensitive changes
4. **Maintainer Approval**: Final approval from module maintainers

## 🏆 Contributor Levels

### 🌟 Contributor
- Submit PRs and issues
- Participate in discussions
- Help with documentation

### 🚀 Regular Contributor
- Consistent contributions
- Help review other PRs
- Mentor new contributors

### 👑 Maintainer
- Module ownership
- Release management
- Strategic planning

## 📜 Code of Conduct

We follow the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). Please read and follow these guidelines to ensure a welcoming environment for all contributors.

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as this project.

---

**Happy Contributing!** 🎉

For questions or assistance, don't hesitate to reach out to our maintainers or open an issue.
