package com.example.dbsqlorm;

import io.github.cdimascio.dotenv.Dotenv;
import java.util.Optional;

public final class Env {
  private static final Dotenv dotenv = Dotenv.configure()
      .directory("..")
      .ignoreIfMissing()
      .load();

  private Env() {}

  public static String get(String key) {
    return Optional.ofNullable(System.getenv(key))
        .orElseGet(() -> dotenv.get(key));
  }

  public static String require(String key) {
    String val = get(key);
    if (val == null || val.isEmpty()) {
      throw new IllegalStateException("Missing required env: " + key);
    }
    return val;
  }
}
