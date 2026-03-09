plugins {
  // ...

  // Add the dependency for the Google services Gradle plugin
  // NOTE: Version is managed in android/settings.gradle.kts (pluginManagement).
  // Keeping a second version declaration here causes Gradle classpath conflicts.
  id("com.google.gms.google-services") apply false

}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Suppress "source/target value 8 is obsolete" warnings emitted by
// third-party plugins that still compile with Java 8.
subprojects {
    tasks.withType<JavaCompile>().configureEach {
        options.compilerArgs.addAll(listOf("-Xlint:-options"))
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
