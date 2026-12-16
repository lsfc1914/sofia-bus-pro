package com.sofiabuspro.nativeapp.di

import com.sofiabuspro.nativeapp.data.MockTransitRepository
import com.sofiabuspro.nativeapp.data.TransitRepository
import dagger.Binds
import dagger.Module
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
abstract class TransitModule {
    @Binds
    @Singleton
    abstract fun bindTransitRepository(repository: MockTransitRepository): TransitRepository
}
