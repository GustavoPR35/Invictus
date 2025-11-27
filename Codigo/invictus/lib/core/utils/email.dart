class Email {
  String username;
  String domain;
  Email(this.username, this.domain);

  bool validDomain() {
    switch (domain) {
      case "gmail.com":
        return true;
      case "outlook.com":
        return true;
      case "hotmail.com":
        return true;
      default:
        return false;
    }
  }

  String toString() {
    return "$username@$domain";
  }
}
