allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// home_widget asks for kotlinx-coroutines-android:1.+, which in Dec 2026
// resolves to 1.12.0-rc01: built with Kotlin 2.3, unreadable by our Kotlin
// 2.1 compiler ("Module was compiled with an incompatible version"). Pin the
// stable line WorkManager itself requests, in every module (a force in :app
// doesn't reach home_widget's own compile classpath).
allprojects {
    configurations.all {
        resolutionStrategy {
            force("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0")
            force("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0")
            force("org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.9.0")
            // Glance pin from app/build.gradle.kts, applied here too so
            // home_widget compiles against the same stable 1.1.1 it ships with.
            force("androidx.glance:glance-appwidget:1.1.1")
            force("androidx.glance:glance:1.1.1")
        }
    }
}

subprojects {
    if (name == "flutter_qiblah") {
        tasks.withType(org.jetbrains.kotlin.gradle.tasks.KotlinCompile::class.java).configureEach {
            kotlinOptions {
                jvmTarget = "17"
            }
        }
    }
    // home_widget's own build.gradle hardcodes Java/Kotlin 1.8; RevenueCat's
    // newer Kotlin stdlib (pulled in transitively) is built with a higher JVM
    // target and can't be inlined into that. `afterEvaluate` is required here
    // because home_widget's own build.gradle sets these to 1.8 when its
    // script body runs, which is after this subprojects{} closure fires —
    // only afterEvaluate lets our override run last and win.
    if (name == "home_widget") {
        afterEvaluate {
            extensions.findByType(com.android.build.gradle.BaseExtension::class.java)?.apply {
                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }
            }
            tasks.withType(org.jetbrains.kotlin.gradle.tasks.KotlinCompile::class.java).configureEach {
                kotlinOptions {
                    jvmTarget = "17"
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
