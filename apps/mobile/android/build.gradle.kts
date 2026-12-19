allprojects {
    repositories {
        configureEach {
            if (this is org.gradle.api.artifacts.repositories.MavenArtifactRepository &&
                url.toString().contains("/download.flutter.io")
            ) {
                content {
                    includeGroup("io.flutter")
                }
            }
        }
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
    // Flutter's integration_test module uses dynamic AndroidX Test selectors.
    // Pin versions meeting those selectors so resolution does not rely on
    // unavailable Maven version-list metadata.
    configurations.configureEach {
        resolutionStrategy.eachDependency {
            when (requested.group to requested.name) {
                "androidx.test" to "runner" -> useVersion("1.3.0")
                "androidx.test" to "rules" -> useVersion("1.2.0")
                "androidx.test.espresso" to "espresso-core" -> useVersion("3.3.0")
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
