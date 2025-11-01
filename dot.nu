#!/usr/bin/env nu

source scripts/common.nu
source scripts/kubernetes.nu
source scripts/ingress.nu
source scripts/anthropic.nu
source scripts/openai.nu
source scripts/dot-ai.nu
source scripts/kagent.nu

def main [] {}

def "main setup" [] {

    main create kubernetes kind

    main apply ingress nginx --provider kind

    let anthropic = main get anthropic

    let openai = main get openai

    kubectl create namespace a-team

    kubectl --namespace a-team apply --filename examples/stress.yaml

    (
        main apply dot-ai
            --anthropic-api-key $anthropic.token
            --openai-api-key $openai.token
    )

    (
        kubectl create secret generic dot-ai-kmcp-secrets
            --namespace dot-ai
            --from-literal $"ANTHROPIC_API_KEY=($anthropic.token)"
            --from-literal $"OPENAI_API_KEY=($openai.token)"
    )

    main apply kagent --anthropic-api-key $anthropic.token

    main print source

}

def "main destroy" [] {

    main destroy kubernetes kind

}
